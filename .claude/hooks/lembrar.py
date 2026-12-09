#!/usr/bin/env python3
import os
p = os.path.join(os.environ.get("CLAUDE_PROJECT_DIR", "."), "aprendizado", "INDICE.md")
if os.path.exists(p):
    print(open(p, encoding="utf-8").read())
    print("Antes de agir, abra em aprendizado/licoes/ a lição que tiver relação com a tarefa.")
