# Mini ERP (legado didático)
ERP de varejo em Lazarus/Free Pascal (`{$mode delphi}`) com SQLite: caixa, pedidos, cadastros,
compras, estoque, financeiro e relatórios. Tem problemas de propósito; não é para produção.
Projeto: `erp.lpr` / `erp.lpi`. Toda tela precisa estar no `uses` e nos `CreateForm` do `erp.lpr`.

## Mapa de `src/`
- `telas/`: formulários (`.pas` + `.lfm`). `uFrmX` lista, `uFrmXCad` edita. Menu em `uFrmPrincipal`.
- `cadastros/`: regras e SQL dos cadastros (cliente, produto, fornecedor, cupom...).
- `vendas/`: pedido, caixa, desconto, devolução, comissão, orçamento, promoção.
- `estoque/`, `financeiro/`, `fiscal/`: compras e inventário; contas, caixa e juros; nota e impostos.
- `relatorios/`: um relatório por unidade, mais `uExportaCSV` e `uPainel`.
- `comum/`: conexão, estrutura do banco, config, globais, formatação, validação, `uFuncoes`.

## Compilar
- `./build.sh` compila (`./build.sh run` abre, `./build.sh reset` apaga o banco). Feito para macOS.
- No Windows: `C:\Lazarus\lazbuild.exe --lazarusdir=C:\Lazarus --ws=win32 erp.lpi`, e `sqlite3.dll` ao lado do `erp.exe`.
- Caminhos do projeto não podem conter `:`. `erp.exe` e `sqlite3.dll` ficam fora do git.

## Onde mora cada regra
- Não existe um cálculo único de total de pedido: são 4 cópias que divergem. Nenhuma é compartilhada.
- Pedido de balcão: `src/telas/uFrmPedido.pas:106` (`btnFecharClick`) calcula desconto, imposto, frete e total.
- Gravação do pedido, estoque e título: `src/vendas/uPedido.pas:18` (`GravarPedido`).
- Alíquotas por UF: `src/comum/uFuncoes.pas:117`. Frente de caixa: `src/vendas/uVendaCaixa.pas:15` (`DescontoCaixa`).
- Nota fiscal: `src/fiscal/uImpostos.pas:18` (`CalculaNota`). Relatório de vendas: `src/relatorios/uRelVendas.pas:36`.
- Arredondamento: o pedido trunca (`Int`); caixa, nota e relatório usam `Round`.
- Codificação: seis `.pas` estão em Windows-1252; ver `.claude/rules/encoding.md`.

## Como investigar (obrigatório)
Pergunta ou levantamento sobre o sistema se responde delegando: NÃO leia código na janela principal. Chame no máximo 3 agentes `explorador` em paralelo, cada um com um assunto, e responda só com o que eles devolverem, sem conferir os arquivos. Para alterar código, leia só os arquivos que vai editar.
