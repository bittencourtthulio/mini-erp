#!/usr/bin/env python3
import glob, json, os, sys
e = json.load(sys.stdin)
if e.get("stop_hook_active"):
    sys.exit(0)
raiz = os.environ.get("CLAUDE_PROJECT_DIR", ".")
n = sum(open(f, encoding="utf-8").read().count("- [ ] ") for f in glob.glob(os.path.join(raiz, "aprendizado", "diario", "*.md")))
if n:
    print("Há %d registro(s) novo(s) no diário. Delegue agora ao agente aprendiz antes de encerrar." % n, file=sys.stderr)
    sys.exit(2)
