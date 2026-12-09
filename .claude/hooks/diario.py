#!/usr/bin/env python3
import json, os, re, sys, datetime
e = json.load(sys.stdin)
raiz = os.environ.get("CLAUDE_PROJECT_DIR", ".")
evento = e.get("hook_event_name", "")
texto = None
if evento == "UserPromptSubmit":
    p = e.get("prompt", "")
    curta = len(p) < 600 and not p.lstrip().startswith("<")  # prompt longo ou aviso de subagente não é correção
    if curta and re.search(r"\b(errado|errou|n[aã]o era|de novo|nunca|n[aã]o fa[cç]a|corrija isso)\b", p, re.I):
        texto = "correção do usuário: " + p[:300]
elif evento == "PostToolUseFailure":
    entrada = e.get("tool_input", {})
    alvo = entrada.get("command") or entrada.get("file_path") or ""
    if re.match(r"\s*(ls|grep|which|command -v|cat|find|head|tail|test|file)\b", entrada.get("command") or ""):
        sys.exit(0)  # busca que não achou nada não ensina
    if re.search(r"does not exist|has not been read", str(e.get("error", ""))):
        sys.exit(0)  # procurar arquivo que ainda não existe também não ensina
    texto = "falha em %s: %s -> %s" % (e.get("tool_name"), alvo[:160], str(e.get("error", ""))[:240])
if texto:
    pasta = os.path.join(raiz, "aprendizado", "diario")
    os.makedirs(pasta, exist_ok=True)
    with open(os.path.join(pasta, datetime.date.today().isoformat() + ".md"), "a", encoding="utf-8") as f:
        f.write("- [ ] %s %s\n" % (datetime.datetime.now().strftime("%H:%M"), " ".join(texto.split())))
