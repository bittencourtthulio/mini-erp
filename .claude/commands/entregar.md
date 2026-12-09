---
description: Fluxo de entrega do Mini ERP: plano curto, lições, implementar, testes, revisor, resposta
---
Entregue a tarefa abaixo seguindo este fluxo, sem pular passos e sem pedir confirmação:

Tarefa: $ARGUMENTS

(a) **Plano.** Escreva em até 10 linhas o que será feito e o critério de aceite (como alguém confere que está pronto).
(b) **Lições.** Leia `aprendizado/INDICE.md` e, das lições que tocam esta tarefa, o arquivo em `aprendizado/licoes/`. Aplique o que valer; se não houver, siga em frente.
(c) **Implementar.** Leia só os arquivos que vai editar. Respeite `CLAUDE.md` e as regras de `.claude/rules/` (codificação dos arquivos Windows-1252, regra de cálculo única em `src/vendas/uCalculoPedido.pas`).
(d) **Testes.** Rode `testes/rodar.sh` (no Windows, `bash testes/rodar_win.sh`). Se o comportamento congelado mudar sem ser o objetivo da tarefa, é defeito seu: corrija. NUNCA edite `testes/esperado.txt` para passar.
(e) **Revisor.** Chame o agente `revisor` para olhar o `git diff`; corrija o que ele reprovar e chame de novo se corrigir algo relevante.
(f) **Resposta.** Diga o que mudou, o critério de aceite e como testar (comandos prontos para repetir). Não faça commit sem pedido.
