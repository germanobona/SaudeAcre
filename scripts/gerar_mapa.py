"""Gera mapa/index.html (arquivo único, sem dependências externas) a partir dos dados em dados/.

Uso: python3 scripts/gerar_mapa.py
A lista FORA reproduz coord_status = 'fora_do_municipio' do banco (snapshot de 2026-12-03).
"""
import json, pathlib

RAIZ = pathlib.Path(__file__).resolve().parent.parent
D = RAIZ / "dados"
FORA = set("0196789,0931977,0955981,1059505,2000555,2001187,2831465,2841096,2947110,3076407,3331946,3567923,3591018,4204611,4259882,4273419,4277813,4313518,4411129,4587499,4665627,4813391,4852761,4929888,5171814,5632013,5716519,6925170,6992811,7560591,7564511,7617437,7780818,8069573,8114900,8346623,8456682,9189351,9417702,9890777".split(","))
REGIOES = {"Baixo Acre e Purus": "1200013 1200138 1200179 1200328 1200344 1200385 1200807 1200401 1200435 1200500 1200450",
           "Alto Acre": "1200054 1200104 1200252 1200708",
           "Juruá e Tarauacá/Envira": "1200203 1200302 1200336 1200351 1200393 1200427 1200609"}

mun = sorted(json.load(open(D / "municipios_ac_ibge.json")), key=lambda m: m["nome"])
cod = [str(m["id"]) for m in mun]
idx6 = {c[:6]: i for i, c in enumerate(cod)}
reg_de = {c: r for r, cs in REGIOES.items() for c in cs.split()}
geo = {}
for arq in ("geocodificacao_cnes_2026-12-03.json", "geocodificacao_cnes_sem_coordenada_2026-12-03.json"):
    for k, v in json.load(open(D / arq))["resultados"].items():
        if v["aceito"]:
            geo[k] = v

GRUPOS = [("Atenção básica", [1, 2, 71, 74]), ("Hospitais e urgência", [5, 7, 15, 20, 21, 61, 62, 73]),
          ("Clínicas e policlínicas", [4, 36]), ("Consultórios isolados", [22]),
          ("Diagnóstico e terapia", [39, 80, 67, 69, 79]), ("Farmácias", [43]), ("Atenção psicossocial", [70, 78]),
          ("Saúde indígena", [72]), ("Unidades móveis", [32, 40, 42]), ("Gestão, vigilância e outros", [])]
grupo_de = {c: i for i, (_, cs) in enumerate(GRUPOS) for c in cs}
tipos = {str(t["codigo_tipo_unidade"]): [t["descricao_tipo_unidade"].capitalize(), grupo_de.get(t["codigo_tipo_unidade"], len(GRUPOS) - 1)]
         for t in json.load(open(D / "cnes_tipos_unidade_2026-12-03.json"))["tipos_unidade"]}
NAT = {"1": 0, "2": 1, "4": 3}  # 1º dígito da natureza jurídica; demais -> 2 (sem fins lucrativos e outras)

pontos = []  # um registro por estabelecimento; lon/lat nulos quando não há ponto utilizável
for e in json.load(open(D / "cnes_ac_api_2026-12-03.json")):
    cnes = str(e["codigo_cnes"]).zfill(7)
    lat, lon = e["latitude_estabelecimento_decimo_grau"], e["longitude_estabelecimento_decimo_grau"]
    if lat is not None and lon is not None and cnes not in FORA:
        fonte = 0
    elif cnes in geo:
        lat, lon, fonte = geo[cnes]["lat"], geo[cnes]["lon"], 1 if geo[cnes]["precisao"] == "numero" else 2
    else:
        lat = lon = None
        fonte = -1
    pontos.append([lon and round(lon, 5), lat and round(lat, 5), fonte, idx6[str(e["codigo_municipio"])], cnes,
                   (e["nome_fantasia"] or e["nome_razao_social"] or "").strip(), str(e["codigo_tipo_unidade"]),
                   NAT.get(str(e["descricao_natureza_juridica_estabelecimento"] or "")[:1], 2),
                   int(bool(e["codigo_motivo_desabilitacao_estabelecimento"])),
                   int(e["estabelecimento_faz_atendimento_ambulatorial_sus"] == "SIM")])

malha = {f["properties"]["codarea"]: f["geometry"] for f in json.load(open(D / "malha_municipios_ac_ibge.json"))["features"]}
polig = []
for c in cod:
    g = malha[c]
    aneis = g["coordinates"] if g["type"] == "Polygon" else [a for p in g["coordinates"] for a in p]
    polig.append([[[round(x, 4), round(y, 4)] for x, y in a] for a in aneis])

dados = {"mun": [{"n": m["nome"], "r": reg_de[c]} for m, c in zip(mun, cod)],
         "polig": polig, "pontos": pontos, "regioes": list(REGIOES), "tipos": tipos, "grupos": [g for g, _ in GRUPOS]}
html = (RAIZ / "scripts" / "mapa_modelo.html").read_text(encoding="utf-8").replace(
    "/*DADOS*/null", json.dumps(dados, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/"))
(RAIZ / "mapa" / "index.html").write_text(html, encoding="utf-8")
print(len(pontos), "estabelecimentos;", {k: sum(1 for p in pontos if p[2] == k) for k in (0, 1, 2, -1)})
