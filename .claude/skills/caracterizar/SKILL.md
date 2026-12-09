---
name: caracterizar
description: Congela o comportamento atual de uma regra do sistema com testes de caracterização antes de mudar o código. Use antes de refatorar ou corrigir qualquer regra (pedido, desconto, frete, imposto, estoque, nota...).
---
# Teste de caracterização

Objetivo: fotografar o que o sistema FAZ HOJE, inclusive o que está errado, para que qualquer mudança apareça como diferença. O teste não diz o que é certo; diz o que mudou.

## Procedimento
1. **Ler a regra de verdade.** Abra o código que decide (desconto, frete, imposto, limite...) e anote cada `if`, cada limite (`>`, `>=`, `<`) e cada arredondamento (`Int`, `Round`). Ache também as cópias da regra em outros lugares (nota, relatório, orçamento). Se for só levantamento, use o agente `explorador`.
2. **Conferir os dados de partida** em `src/comum/uBanco_Estrutura.pas` (preços, clientes, limites de crédito, estoque). Um caso não pode estourar estoque nem limite de crédito: isso abre uma caixa de mensagem e trava o teste.
3. **Escolher casos nos limites**, não no meio: cada tipo de cliente, cada UF, o valor exatamente no limite (ex.: 500 e 1000), um centavo de cada lado, e casos em que o arredondamento muda o resultado. Entre 6 e 8 casos por regra; cada um com nome que diga o que testa.
4. **Escrever os casos** em `testes/casos.inc` com `Pedido('nome', ClienteId, [Produto, Qtd, ...]);` e uma única `Conferencia('nome', N);` no fim, com N igual ao número de pedidos.
5. **Congelar.** Sem `testes/esperado.txt`, a primeira execução o cria a partir do comportamento atual. Rode `testes/rodar.sh` (macOS) ou `testes/rodar_win.sh` (Windows, Git Bash).
6. **Confirmar.** Rode de novo: deve imprimir `OK: N verificações iguais`. Se não der OK sem ninguém mexer no código, o teste é instável; ache a causa antes de seguir.
7. **Commitar o esperado.txt** junto com os casos. `atual.txt`, o executável e `lib/` são gerados e ficam fora do git.

## Regras inegociáveis
- **NUNCA edite `esperado.txt` para fazer o teste passar.** Ele é a fotografia do comportamento antigo. Se o teste falhou, ou a mudança no código foi um erro (desfaça) ou foi proposital.
- Mudança proposital: mostre ao responsável as linhas `MUDOU` (era / agora), peça aprovação, e só então apague o `esperado.txt` e congele de novo, num commit separado e com mensagem que diga o que mudou e por quê.
- Congelar não é aprovar. Se o comportamento atual parece errado, registre a suspeita (nome do caso ou comentário), mas não "conserte" na fotografia.
- Não altere `src/` ao caracterizar: o objetivo é só observar.
