"""Geocodifica endereços do CNES no Nominatim (OpenStreetMap) e aplica regras de aceite.

Entrada: linhas "cnes|motivo|municipio|logradouro|numero|bairro|cep".
Saída: JSON por CNES com {"aceito": bool, "motivo" | ponto e proveniência}.
Envia só o endereço (sem nome do estabelecimento), 1 consulta por segundo.
Uso: python3 geocodificar_enderecos.py entrada.txt saida.json

Regras de aceite (o teste "cai dentro do município declarado" é feito depois, no banco):
  1. endereço rural, ribeirinho ou de rodovia não é consultado (rua não representa o local);
  2. o nome da via devolvida precisa conter todas as palavras do logradouro cadastrado,
     e resultado sem número precisa ser uma via (não um ponto de interesse de mesmo nome);
  3. resultado no nível da rua em Rio Branco exige o bairro cadastrado no rótulo (ruas homônimas);
  4. fora de Rio Branco, rejeita se houver via homônima a mais de 1 km sem bairro que desempate.
"""
import json, math, re, sys, time, unicodedata, urllib.parse, urllib.request

URL = "https://nominatim.openstreetmap.org/search?"
RURAL = re.compile(r"\bKM ?\d|\bBR ?\d|\bAC ?\d|RAMAL|SERINGAL|COLONIA|COLOCACAO|FAZENDA|COMUNIDADE|PROJETO"
                   r"|^RIO (?!DE JANEIRO)|PARANA DO|^ALTO |ESTRADA|RODOVIA|\bROD\b|ZONA RURAL")
PREFIXO = re.compile(r"^(RUA|R|AVENIDA|AV|TRAVESSA|TV|CONJ|CONJUNTO)\s+")
ABREV = {"AV": "AVENIDA", "R": "RUA", "TV": "TRAVESSA"}
VAZIAS = {"DE", "DO", "DA", "DOS", "DAS", "E"}


def norm(s):
    s = unicodedata.normalize("NFD", s.upper())
    return re.sub(r"[^A-Z0-9 ]", " ", "".join(c for c in s if unicodedata.category(c) != "Mn"))


def palavras(s):
    return {t.lstrip("0") or "0" for t in norm(s).split() if t not in VAZIAS}


def km(a, b):
    dy = (a["lat"] - b["lat"]) * 111.2
    dx = (a["lon"] - b["lon"]) * 111.2 * math.cos(math.radians(a["lat"]))
    return math.hypot(dx, dy)


def buscar(street, city):
    q = urllib.parse.urlencode({"street": street, "city": city, "state": "Acre", "country": "Brasil",
                                "format": "jsonv2", "limit": 5})
    req = urllib.request.Request(URL + q, headers={"User-Agent": "cnes-geocode-script/1.0"})
    time.sleep(1.1)
    return json.load(urllib.request.urlopen(req, timeout=30))


def candidatos(resp, nome_via):
    out = []
    for r in resp:
        if r.get("addresstype") in ("city", "town", "municipality", "suburb", "state", "village", "hamlet"):
            continue
        partes = [p.strip() for p in r["display_name"].split(",")]
        com_numero = partes[0].isdigit()
        via = partes[1] if com_numero else partes[0]
        if not palavras(nome_via) <= palavras(via):
            continue
        if not com_numero and r.get("category") != "highway":
            continue  # nome coincidiu com um ponto de interesse (ex.: escola), não com a via
        out.append({"lat": float(r["lat"]), "lon": float(r["lon"]), "precisao": "numero" if com_numero else "rua",
                    "osm": f'{r.get("osm_type")}/{r.get("osm_id")}', "rotulo": r["display_name"]})
    return out


def geocodificar(mun, rua, num, bairro, cache):
    rua = re.sub(r"\s+SALA\s+\w+$", "", norm(rua).strip())
    rua = " ".join(ABREV.get(t, t) if i == 0 else t for i, t in enumerate(rua.split()))
    if not rua or RURAL.search(rua) or RURAL.search(norm(bairro)):
        return {"aceito": False, "motivo": "endereço rural, ribeirinho ou de rodovia; não consultado"}
    nome = PREFIXO.sub("", rua)
    num = num.lstrip("0") if num.isdigit() else ""
    tentativas = ([f"{num} {rua}"] if num else []) + [rua] + ([nome] if nome != rua else [])
    for t in dict.fromkeys(tentativas):
        if (t, mun) not in cache:
            cache[(t, mun)] = buscar(t, mun)
        cands = candidatos(cache[(t, mun)], nome)
        if not cands:
            continue
        c = cands[0]
        if c["precisao"] == "rua":
            no_bairro = [x for x in cands if palavras(bairro) and palavras(bairro) <= palavras(x["rotulo"])]
            homonima = any(km(c, x) > 1 for x in cands)
            if no_bairro:
                c = no_bairro[0]
            elif mun == "Rio Branco":
                return {"aceito": False, "motivo": "nível da rua em Rio Branco sem bairro coincidente", "resultado": c}
            elif homonima:
                return {"aceito": False, "motivo": "via homônima a mais de 1 km, sem bairro que desempate", "resultado": c}
        return {"aceito": True, "consulta": f"{t}, {mun}, Acre", **c}
    return {"aceito": False, "motivo": "sem resultado compatível no Nominatim"}


def main(entrada, saida):
    out, cache = {}, {}
    for linha in open(entrada, encoding="utf-8"):
        cnes, _motivo, mun, rua, num, bairro, _cep = linha.rstrip("\n").split("|")
        out[cnes] = geocodificar(mun, rua, num, bairro, cache)
        r = out[cnes]
        print(cnes, mun, rua, num, "->", r.get("precisao") or r["motivo"], file=sys.stderr)
    json.dump(out, open(saida, "w", encoding="utf-8"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
