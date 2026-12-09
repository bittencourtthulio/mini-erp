#!/usr/bin/env python3
"""Mede a qualidade de cada unit Pascal e gera mapa/dados.js para o visualizador.
Mede o que é contável (sempre igual). A opinião dos agentes entra por mapa/opinioes/*.json."""
import glob, hashlib, json, os, re, sys
from collections import Counter

raiz = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")

def ler(p):
    b = open(p, "rb").read()
    try:
        return b.decode("utf-8")
    except UnicodeDecodeError:
        return b.decode("cp1252")

arquivos = sorted(glob.glob(os.path.join(raiz, "src", "**", "*.pas"), recursive=True))
fontes = {os.path.splitext(os.path.basename(p))[0]: (p, ler(p)) for p in arquivos}

# texto colado dentro do SQL. IntToStr, NumeroSQL, DataSQL e QuotedStr não injetam nada: não contam.
SEGURAS = r"(?!(?:IntToStr|NumeroSQL|DataSQL|QuotedStr)\b)"
SQL_MONTADO = r"(?:(?:where|values|set|like|=)[^\n]*''%?|(?:\bwhere\b[^\n]*|,\s*)\w+=)'\s*\+\s*" + SEGURAS + r"[A-Za-z]\w*"

def janelas(t):
    ls = [l.strip() for l in t.splitlines() if len(l.strip()) > 3 and not l.strip().startswith("//")]
    return [hashlib.md5("\n".join(ls[i:i + 8]).encode()).hexdigest() for i in range(len(ls) - 7)]

repetidas = Counter(h for _, t in fontes.values() for h in set(janelas(t)))

opinioes = {}
for f in glob.glob(os.path.join(raiz, "mapa", "opinioes", "*.json")):
    try:
        for o in json.load(open(f, encoding="utf-8")):
            opinioes.setdefault(o["unit"], []).append({"gravidade": int(o.get("gravidade", 1)), "texto": str(o["problema"])})
    except Exception as e:
        print("opinião ignorada:", f, e)

units = []
for nome, (p, t) in fontes.items():
    linhas = t.count("\n") + 1
    probs = []
    def achado(qtd, peso, teto, texto):
        if qtd:
            probs.append({"pontos": min(qtd * peso, teto), "texto": texto % qtd})
    achado(len(re.findall(r"except\s*(?://[^\n]*\n\s*)*end", t, re.I)), 28, 56, "%d bloco(s) except vazio: o erro é engolido")
    achado(len(re.findall(SQL_MONTADO, t, re.I)), 12, 48, "%d trecho(s) de SQL montado por concatenação")
    usa = set()
    for bloco in re.findall(r"\buses\b(.*?);", t, re.S):
        usa |= {u.strip() for u in bloco.replace("\n", " ").split(",")}
    if "uGlobais" in usa:
        probs.append({"pontos": 20, "texto": "usa variáveis globais"})
    metodos = re.split(r"\n(?=(?:procedure|function) )", t.split("implementation", 1)[-1])
    maior = max((m.count("\n") for m in metodos), default=0)
    if maior > 28:
        probs.append({"pontos": min((maior - 28) // 2 + 14, 35), "texto": "método com %d linhas" % maior})
    j = janelas(t)
    dup = sum(1 for h in j if repetidas[h] > 1)
    if j and dup * 100 // len(j) > 20:
        probs.append({"pontos": min(dup * 45 // len(j), 32), "texto": "%d%% do código é cópia de outra unit" % (dup * 100 // len(j))})
    if re.search(r"SENHA\w*\s*=\s*'", t, re.I):
        probs.append({"pontos": 30, "texto": "senha fixa no código"})
    if linhas > 220:
        probs.append({"pontos": 10, "texto": "unit com %d linhas" % linhas})
    ops = opinioes.get(nome, [])
    pontos = sum(x["pontos"] for x in probs) + sum(min(o["gravidade"], 3) * 8 for o in ops)
    # cada rotina vira um bloco do mapa: o que é dela fica nela; o que é do arquivo vai para a maior
    rotinas = []
    for k, m in enumerate(metodos):
        cab = re.match(r"\s*(?:procedure|function|constructor|destructor)\s+([\w.]+)", m)
        if not cab:
            continue
        n = m.count("\n") + 1
        r = 28 * len(re.findall(r"except\s*(?://[^\n]*\n\s*)*end", m, re.I))
        r += 12 * len(re.findall(SQL_MONTADO, m, re.I))
        if n > 28:
            r += min((n - 28) // 2 + 14, 35)
        rotinas.append({"nome": cab.group(1).split(".")[-1], "linhas": n, "ruim": r})
    if not rotinas:
        rotinas = [{"nome": nome, "linhas": linhas, "ruim": 0}]
    resto = max(0, pontos - sum(r["ruim"] for r in rotinas))
    max(rotinas, key=lambda r: r["linhas"])["ruim"] += resto
    for r in rotinas:
        r["ruim"] = min(100, r["ruim"])
    units.append({"nome": nome, "pasta": os.path.basename(os.path.dirname(p)), "linhas": linhas, "nota": max(0, 100 - pontos),
                  "problemas": [x["texto"] for x in probs], "rotinas": rotinas, "opinioes": [o["texto"] for o in ops],
                  "usa": sorted(u for u in usa if u in fontes and u != nome)})

total = sum(u["linhas"] for u in units) or 1
resumo = {"units": len(units), "linhas": total, "nota": round(sum(u["nota"] * u["linhas"] for u in units) / total),
          "vermelhas": sum(1 for u in units if u["nota"] < 50), "amarelas": sum(1 for u in units if 50 <= u["nota"] < 80),
          "verdes": sum(1 for u in units if u["nota"] >= 80)}
os.makedirs(os.path.join(raiz, "mapa"), exist_ok=True)
with open(os.path.join(raiz, "mapa", "dados.js"), "w", encoding="utf-8") as f:
    f.write("window.MAPA = " + json.dumps({"resumo": resumo, "units": units}, ensure_ascii=False) + ";\n")
print(json.dumps(resumo, ensure_ascii=False))
print("piores:", ", ".join("%s (%d)" % (u["nome"], u["nota"]) for u in sorted(units, key=lambda u: u["nota"])[:6]))
