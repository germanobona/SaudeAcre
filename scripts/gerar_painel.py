"""Gera painel/index.html (protótipo navegável, arquivo único, sem dependências externas) a partir de dados/.

Uso: python3 scripts/gerar_painel.py
A lista FORA reproduz coord_status = 'fora_do_municipio' do banco (retrato de 2026-12-03).
Telefone, e-mail e CNPJ do cadastro não são levados ao painel.
"""
import json, pathlib

RAIZ = pathlib.Path(__file__).resolve().parent.parent
D = RAIZ / "dados"
RETRATO = "2026-12-03"
FORA = set("0196789,0931977,0955981,1059505,2000555,2001187,2831465,2841096,2947110,3076407,3331946,3567923,3591018,4204611,4259882,4273419,4277813,4313518,4411129,4587499,4665627,4813391,4852761,4929888,5171814,5632013,5716519,6925170,6992811,7560591,7564511,7617437,7780818,8069573,8114900,8346623,8456682,9189351,9417702,9890777".split(","))
REGIOES = {"Baixo Acre e Purus": "1200013 1200138 1200179 1200328 1200344 1200385 1200807 1200401 1200435 1200500 1200450",
           "Alto Acre": "1200054 1200104 1200252 1200708",
           "Juruá e Tarauacá/Envira": "1200203 1200302 1200336 1200351 1200393 1200427 1200609"}
GRUPOS = [("Atenção básica", [1, 2, 71, 74]), ("Hospitais e urgência", [5, 7, 15, 20, 21, 61, 62, 73]),
          ("Clínicas e policlínicas", [4, 36]), ("Consultórios isolados", [22]),
          ("Diagnóstico e terapia", [39, 80, 67, 69, 79]), ("Farmácias", [43]), ("Atenção psicossocial", [70, 78]),
          ("Saúde indígena", [72]), ("Unidades móveis", [32, 40, 42]), ("Gestão, vigilância e outros", [])]
# Natureza pelo 1º dígito do código de natureza jurídica: 0 pública, 1 empresa privada, 2 sem fins lucrativos.
# Pessoa física (4xxx) e códigos fora da tabela (ex.: 8885) ficam fora do painel.
# A esfera (estadual, municipal, dupla) vem do campo tipo_gestao do cadastro (gestão no SUS).
def categoria(nj):
    return {"1": 0, "2": 1, "3": 2}.get(nj[:1], -1)

mun = sorted(json.load(open(D / "municipios_ac_ibge.json")), key=lambda m: m["nome"])
cod = [str(m["id"]) for m in mun]
idx6 = {c[:6]: i for i, c in enumerate(cod)}
reg_de = {c: r for r, cs in REGIOES.items() for c in cs.split()}
geo = {}
for arq in ("geocodificacao_cnes_2026-12-03.json", "geocodificacao_cnes_sem_coordenada_2026-12-03.json"):
    for k, v in json.load(open(D / arq))["resultados"].items():
        if v["aceito"]:
            geo[k] = v

# Pontos da Prefeitura de Rio Branco (RBGeo) adotados no lugar do cadastro: só os marcados usar = true (ver metodo no arquivo).
local = {r["cnes"]: r for r in json.load(open(D / "rbgeo_usf_urap.json"))["registros"] if r["usar"]}

grupo_de = {c: i for i, (_, cs) in enumerate(GRUPOS) for c in cs}
tipos = {str(t["codigo_tipo_unidade"]): [t["descricao_tipo_unidade"].capitalize(), grupo_de.get(t["codigo_tipo_unidade"], len(GRUPOS) - 1)]
         for t in json.load(open(D / "cnes_tipos_unidade_2026-12-03.json"))["tipos_unidade"]}
txt = lambda s: (s or "").strip()

pontos, fora = [], {"pf": 0, "outros": 0}  # um registro por estabelecimento; lon/lat nulos quando não há ponto utilizável
for e in json.load(open(D / f"cnes_ac_api_{RETRATO}.json")):
    nj = str(e["descricao_natureza_juridica_estabelecimento"] or "")
    cat = categoria(nj)
    if cat < 0:
        fora["pf" if nj[:1] == "4" else "outros"] += 1
        continue
    cnes = str(e["codigo_cnes"]).zfill(7)
    lat, lon = e["latitude_estabelecimento_decimo_grau"], e["longitude_estabelecimento_decimo_grau"]
    if cnes in local:
        lat, lon, fonte = local[cnes]["lat"], local[cnes]["lon"], 3
    elif lat is not None and lon is not None and cnes not in FORA:
        fonte = 0
    elif cnes in geo:
        lat, lon, fonte = geo[cnes]["lat"], geo[cnes]["lon"], 1 if geo[cnes]["precisao"] == "numero" else 2
    else:
        lat = lon = None
        fonte = -1
    pontos.append([lon and round(lon, 5), lat and round(lat, 5), fonte, idx6[str(e["codigo_municipio"])], cnes,
                   txt(e["nome_fantasia"]) or txt(e["nome_razao_social"]), str(e["codigo_tipo_unidade"]),
                   cat,
                   int(bool(e["codigo_motivo_desabilitacao_estabelecimento"])),
                   int(e["estabelecimento_faz_atendimento_ambulatorial_sus"] == "SIM"),
                   txt(e["endereco_estabelecimento"]), txt(e["numero_estabelecimento"]), txt(e["bairro_estabelecimento"]),
                   txt(e["codigo_cep_estabelecimento"]), e["data_atualizacao"], nj, txt(e["tipo_gestao"])])

malha = {f["properties"]["codarea"]: f["geometry"] for f in json.load(open(D / "malha_municipios_ac_ibge.json"))["features"]}
polig = []
for c in cod:
    g = malha[c]
    aneis = g["coordinates"] if g["type"] == "Polygon" else [a for p in g["coordinates"] for a in p]
    polig.append([[[round(x, 4), round(y, 4)] for x, y in a] for a in aneis])

import csv
linhas = list(csv.DictReader(open(D / "leitos_ac_2026.csv", encoding="utf-8")))
meses = sorted({x["COMP"] for x in linhas})
no_painel = {p[4] for p in pontos}
num = lambda x, k: int(float(x[k] or 0))
leitos = {}  # por CNES: s = [existentes, SUS, UTI, UTI SUS] por mês (None se ausente); d = UTI por tipo no último mês em que aparece
for x in linhas:
    if x["CNES"] not in no_painel: continue
    u = leitos.setdefault(x["CNES"], {"s": [None] * len(meses), "d": None})
    u["s"][meses.index(x["COMP"])] = [num(x, "LEITOS_EXISTENTES"), num(x, "LEITOS_SUS"), num(x, "UTI_TOTAL_EXIST"), num(x, "UTI_TOTAL_SUS")]
    u["d"] = [num(x, f"UTI_{k}_EXIST") for k in ("ADULTO", "PEDIATRICO", "NEONATAL", "QUEIMADO", "CORONARIANA")]
pop = json.load(open(D / "populacao_ac_ibge.json"))["series"]
fila = json.load(open(D / "fila_regulacao_2026-12-03.json"))  # AC-FILA: agregados publicados pela SESACRE
# BR-SIH: agregados de dados/sih_ac_agregado.json (scripts/agrega_sih.py). Para o painel, soma os 12 meses por residência e hospital.
sih_b = json.load(open(D / "sih_ac_agregado.json"))
fl, por_mes, uf_res = {}, {}, {}
for comp, res, cnes, mov, aih, dias, valor, ob in sih_b["fluxo"]:
    por_mes[comp] = por_mes.get(comp, 0) + aih
    if res not in idx6:
        uf_res[res[:2]] = uf_res.get(res[:2], 0) + aih
    k = (idx6.get(res, -1), cnes, idx6[mov])
    v = fl.setdefault(k, [0, 0, 0.0, 0])
    v[0] += aih; v[1] += dias; v[2] += valor; v[3] += ob
cap = {}
for res, c, aih, ob in sih_b["capitulo"]:
    v = cap.setdefault(c, [0, 0]); v[0] += aih; v[1] += ob
sih = {"consulta": sih_b["consulta"], "meses": sorted(por_mes.items()), "uf": uf_res,
       "fl": [[*k, v[0], v[1], round(v[2]), v[3]] for k, v in sorted(fl.items())], "cap": sorted(([c, *v] for c, v in cap.items()), key=lambda x: -x[1])}
dados = {"retrato": RETRATO, "sih": sih, "fila": {k: v for k, v in fila.items() if k not in ("metodo", "sha256_html")}, "fora": fora, "leitos": {"meses": meses, "u": leitos}, "popAno": pop["estimativa"]["ano"], "censoAno": pop["censo"]["ano"],
         "mun": [{"n": m["nome"], "r": reg_de[c], "c": c, "p": pop["estimativa"]["municipios"][c], "pc": pop["censo"]["municipios"][c]} for m, c in zip(mun, cod)],
         "polig": polig, "pontos": pontos, "regioes": list(REGIOES), "tipos": tipos, "grupos": [g for g, _ in GRUPOS]}
html = (RAIZ / "scripts" / "painel_modelo.html").read_text(encoding="utf-8").replace(
    "/*DADOS*/null", json.dumps(dados, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/"))
(RAIZ / "painel").mkdir(exist_ok=True)
(RAIZ / "painel" / "index.html").write_text(html, encoding="utf-8")
print(len(pontos), "estabelecimentos;", fora, {k: sum(1 for p in pontos if p[2] == k) for k in (0, 1, 2, 3, -1)})
