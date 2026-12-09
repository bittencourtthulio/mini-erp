---
description: Gera o mapa 3D de qualidade do código (medição por script + opinião de agentes)
---
Gere o mapa de qualidade. Medição (script) e opinião (agentes) ficam separadas.

1. Chame o agente `avaliador` EM PARALELO, numa única mensagem com 4 chamadas, uma para cada pasta: `vendas`, `fiscal`, `telas`, `cadastros`. Passe a cada um só o nome da pasta, e que grave `mapa/opinioes/<pasta>.json`. Se o agente `avaliador` não existir na sessão, use um subagente genérico com as mesmas instruções (arquivo `.claude/agents/avaliador.md`).
2. Quando os 4 terminarem, rode `python3 mapa/medir.py .` (no Windows, `python mapa/medir.py .`). Não leia o código nem o script.
3. Abra `mapa/visualizador.html` no navegador (`open` no Mac, `start` no Windows).
4. Responda em até 10 linhas: nota geral, os 3 piores arquivos e como explorar o mapa.
