"""Lê os arquivos RDAC*.dbc do SIH/SUS (AIH reduzida, DATASUS) em dados/sih/ e grava só agregados em dados/sih_ac_agregado.json.

Uso: python3 scripts/agrega_sih.py
Os arquivos .dbc têm um registro por internação; eles não vão para o repositório nem para o banco.
O que sai daqui: contagens por competência, município de residência e hospital (CNES), e por capítulo da CID-10.
Formato .dbc: cabeçalho DBF + 4 bytes + registros comprimidos (PKWARE DCL "implode"); o descompressor abaixo
segue o algoritmo público "blast" (Mark Adler, zlib/contrib/blast).
"""
import hashlib, json, pathlib, struct, sys
from collections import defaultdict

RAIZ = pathlib.Path(__file__).resolve().parent.parent
PASTA = RAIZ / "dados" / "sih"
CONSULTA = "2026-12-03"

LITLEN = [11, 124, 8, 7, 28, 7, 188, 13, 76, 4, 10, 8, 12, 10, 12, 10, 8, 23, 8, 9, 7, 6, 7, 8, 7, 6, 55, 8, 23, 24, 12, 11, 7, 9, 11, 12, 6, 7, 22, 5, 7, 24, 6, 11, 9, 6, 7, 22, 7, 11, 38, 7, 9, 8, 25, 11, 8, 11, 9, 12, 8, 12, 5, 38, 5, 38, 5, 11, 7, 5, 6, 21, 6, 10, 53, 8, 7, 24, 10, 27, 44, 253, 253, 253, 252, 252, 252, 13, 12, 45, 12, 45, 12, 61, 12, 45, 44, 173]
LENLEN = [2, 35, 36, 53, 38, 23]
DISTLEN = [2, 20, 53, 230, 247, 151, 248]
BASE = [3, 2, 4, 5, 6, 7, 8, 9, 10, 12, 16, 24, 40, 72, 136, 264]
EXTRA = [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8]


def tabela(rep):
    """Devolve {(comprimento, código): símbolo} a partir da forma compacta dos comprimentos."""
    comp = []
    for r in rep:
        comp += [r & 15] * ((r >> 4) + 1)
    cont = [0] * 14
    for c in comp:
        cont[c] += 1
    prim, cod = [0] * 14, 0
    for n in range(1, 14):
        prim[n] = cod
        cod = (cod + cont[n]) << 1
    prox, t = prim[:], {}
    for s, c in enumerate(comp):
        if c:
            t[(c, prox[c])] = s
            prox[c] += 1
    return t


def blast(dados):
    pos, buf, nb = 0, 0, 0

    def bits(n):
        nonlocal pos, buf, nb
        while nb < n:
            buf |= dados[pos] << nb
            pos += 1
            nb += 8
        v = buf & ((1 << n) - 1)
        buf >>= n
        nb -= n
        return v

    def decod(t):
        cod = 0
        for n in range(1, 14):
            cod = (cod << 1) | (bits(1) ^ 1)
            if (n, cod) in t:
                return t[(n, cod)]
        raise ValueError("código inválido")

    lit, dic = bits(8), bits(8)
    if lit > 1 or not 4 <= dic <= 6:
        raise ValueError("cabeçalho de compressão inesperado")
    tl, tn, td = tabela(LITLEN), tabela(LENLEN), tabela(DISTLEN)
    saida = bytearray()
    while True:
        if bits(1):
            s = decod(tn)
            n = BASE[s] + bits(EXTRA[s])
            if n == 519:
                break
            k = 2 if n == 2 else dic
            d = (decod(td) << k) + bits(k) + 1
            ini = len(saida) - d
            if ini < 0:
                raise ValueError("distância além do início")
            for i in range(n):
                saida.append(saida[ini + i])
        else:
            saida.append(decod(tl) if lit else bits(8))
    return bytes(saida)


def ler_dbc(caminho):
    bruto = caminho.read_bytes()
    tam_cab, tam_reg = struct.unpack("<HH", bruto[8:12])
    nreg = struct.unpack("<I", bruto[4:8])[0]
    campos, p = [], 32
    while bruto[p] != 0x0D:
        campos.append((bruto[p:p + 11].split(b"\0")[0].decode(), bruto[p + 16]))
        p += 32
    corpo = blast(bruto[tam_cab + 4:])
    if len(corpo) < nreg * tam_reg:
        raise ValueError(f"{caminho.name}: esperados {nreg * tam_reg} bytes, lidos {len(corpo)}")
    desloc, o = {}, 1
    for nome, tam in campos:
        desloc[nome] = (o, o + tam)
        o += tam
    for i in range(nreg):
        r = corpo[i * tam_reg:(i + 1) * tam_reg]
        yield lambda nome, r=r: r[desloc[nome][0]:desloc[nome][1]].decode("latin-1").strip()
    ler_dbc.ultimo = (nreg, hashlib.sha256(bruto).hexdigest())


def capitulo(cid):
    """Capítulo da CID-10 pelo código do diagnóstico principal."""
    l, n = cid[:1], int(cid[1:3]) if cid[1:3].isdigit() else -1
    faixas = [("A", 0, "B", 99, "I"), ("C", 0, "D", 48, "II"), ("D", 50, "D", 89, "III"), ("E", 0, "E", 90, "IV"), ("F", 0, "F", 99, "V"),
              ("G", 0, "G", 99, "VI"), ("H", 0, "H", 59, "VII"), ("H", 60, "H", 95, "VIII"), ("I", 0, "I", 99, "IX"), ("J", 0, "J", 99, "X"),
              ("K", 0, "K", 93, "XI"), ("L", 0, "L", 99, "XII"), ("M", 0, "M", 99, "XIII"), ("N", 0, "N", 99, "XIV"), ("O", 0, "O", 99, "XV"),
              ("P", 0, "P", 96, "XVI"), ("Q", 0, "Q", 99, "XVII"), ("R", 0, "R", 99, "XVIII"), ("S", 0, "T", 98, "XIX"), ("V", 0, "Y", 98, "XX"),
              ("Z", 0, "Z", 99, "XXI"), ("U", 0, "U", 99, "XXII")]
    for a, x, b, y, c in faixas:
        if (a, x) <= (l, n) <= (b, y):
            return c
    return "?"


def main():
    arquivos = sorted(PASTA.glob("RDAC*.dbc"))
    if not arquivos:
        sys.exit("sem arquivos em dados/sih/")
    fluxo = defaultdict(lambda: [0, 0, 0.0, 0])   # (competência, munic. residência, CNES, munic. internação) -> [AIH, dias, valor, óbitos]
    cap = defaultdict(lambda: [0, 0])             # (munic. residência, capítulo) -> [AIH, óbitos]
    fontes, campos_faltando = [], set()
    for arq in arquivos:
        n = 0
        for c in ler_dbc(arq):
            comp = c("ANO_CMPT") + c("MES_CMPT").zfill(2)
            res, mov, cnes = c("MUNIC_RES"), c("MUNIC_MOV"), c("CNES").zfill(7)
            morte = 1 if c("MORTE") == "1" else 0
            f = fluxo[(comp, res, cnes, mov)]
            f[0] += 1; f[1] += int(c("DIAS_PERM") or 0); f[2] += float(c("VAL_TOT") or 0); f[3] += morte
            k = cap[(res, capitulo(c("DIAG_PRINC")))]
            k[0] += 1; k[1] += morte
            n += 1
        nreg, sha = ler_dbc.ultimo
        assert n == nreg
        fontes.append({"arquivo": arq.name, "registros": nreg, "sha256": sha})
        print(arq.name, nreg)
    saida = {
        "fonte": "Ministério da Saúde, DATASUS, SIH/SUS, AIH reduzida (arquivos RDAC), ftp.datasus.gov.br/dissemin/publicos/SIHSUS/200801_/Dados/",
        "consulta": CONSULTA,
        "metodo": "Um registro do arquivo = uma AIH aprovada, processada pelos gestores do Acre na competência do arquivo. Aqui só agregados: "
                  "contagem de AIH, soma de dias de permanência, soma do valor total e óbitos, por competência de processamento, município de "
                  "residência (6 dígitos), CNES e município do hospital; e por capítulo da CID-10 do diagnóstico principal. "
                  "Internações de moradores do Acre em outros estados não estão nestes arquivos.",
        "arquivos": fontes,
        "fluxo_colunas": ["competencia", "munic_res", "cnes", "munic_mov", "aih", "dias", "valor", "obitos"],
        "fluxo": [[*k, v[0], v[1], round(v[2], 2), v[3]] for k, v in sorted(fluxo.items())],
        "capitulo_colunas": ["munic_res", "capitulo_cid10", "aih", "obitos"],
        "capitulo": [[*k, *v] for k, v in sorted(cap.items())],
    }
    (RAIZ / "dados" / "sih_ac_agregado.json").write_text(json.dumps(saida, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print("total", sum(f["registros"] for f in fontes), "AIH;", len(saida["fluxo"]), "linhas de fluxo")


if __name__ == "__main__":
    main()
