# Plano do ciclo 6: tirar a cidade do vermelho

Nota antes: **82**, 13 arquivos vermelhos (nota < 50), 12 amarelos, 100 verdes (125 unidades).
Vermelhos: uCliente, uCupom, uFornecedor, uFuncionario, uPontoCaixa, uTransportadora, uFuncoes, uFrmPedido,
uDevolucao, uImpostos, uConsultaPedido, uFrmFrenteCaixa, uFrmPrincipal.
Meta: nenhum vermelho e nota geral >= 90.

## Decisões já tomadas
- A regra de total OFICIAL é a da tela de pedido, agora em `src/vendas/uCalculoPedido.pas` (`CalcularPedido`, `AliquotaUF`).
  JÁ FEITO: tela, nota fiscal (valor = total do pedido, ICMS = imposto do pedido), relatório de vendas, orçamento e caixa
  (`TotaisCaixa` em uVendaCaixa, cliente 6) usam essa unit. Mudança esperada no teste: nota fiscal, relatório, orçamento.
- `testes/` não se altera. Nomes e assinaturas que `testes/testes.lpr` usa ficam iguais: `Conectar`, `PastaDados`, `Valor`,
  `PrecoProduto`, `LimiteDisponivel`, `TotalOrcamento(ClienteId, Subtotal)`, `RelatorioVendas(TStrings)`,
  `ComissaoVendedor(Mes)`, `gPedidoAtual` (em uGlobais, continua existindo e preenchido), os componentes e eventos de `TFrmPedido`
  (`FormShow`, `cboCliente`, `cboProduto`, `edtQtd`, `btnAddClick`, `grd`, `btnFecharClick`, `memTotais`, `btnNotaClick`, `btnLimparClick`).
- `src/comum/uConfig.pas` é PROTEGIDO: não mexer.
- Arquivo em Windows-1252 continua em Windows-1252: uCliente, uFuncoes, uContasReceber, uImpostos, uRelVendas, uFrmPedido.
  Nesses seis NÃO use Edit/Write: edite com Python lendo bytes, `decode('cp1252')`, `encode('cp1252')`, preservando CRLF.
  Os outros .pas são UTF-8/ASCII com CRLF: ao editar mantenha CRLF (a ferramenta Edit preserva).

## Como o mapa mede (alvo: zero pontos em tudo)
- `except` vazio (inclui só comentário): 28 cada. Erro nunca é engolido: deixe propagar, ou trate de verdade (mensagem/log + devolver falha).
- SQL montado: 12 cada. Texto vira `QuotedStr(x)`; número `NumeroSQL`/`IntToStr`/`DataSQL` (esses não contam). Não cole variável string solta.
- `uGlobais` no `uses`: 20. Troque por parâmetro, campo ou retorno de função.
- Método com mais de 28 linhas: perde pontos. Divida em rotinas pequenas (<= 28 linhas incluindo cabeçalho), sem mudar o comportamento.
- Cópia: janelas de 8 linhas iguais em outra unit (> 20% da unit). Unit com mais de 220 linhas: 10. Senha fixa `SENHA... = '...'`: 30.
- Cada opinião em `mapa/opinioes/*.json` pesa 8 x gravidade. Resolva TODAS as da sua pasta de verdade (validar dados antes de gravar etc.).
- Você pode medir: `C:\Users\Acer\AppData\Local\Programs\Python\Python312\python.exe mapa/medir.py .` (opiniões ainda contam até o revisor regravá-las).

## Acordos de interface entre grupos (não mudar assinatura usada por outro grupo)
- `uConexao` (grupo d) ganha: `procedure IniciarLote; procedure ConfirmarLote; procedure DesfazerLote;`. Dentro de um lote `Executar` NÃO
  confirma; `ConfirmarLote` faz CommitRetaining; `DesfazerLote` faz RollbackRetaining. O grupo b usa isso em GravarPedido/CancelarPedido.
- `uContasReceber` (grupo d) ganha `BaixarTitulo(Id: Integer; ValorPago: Double)` além do existente `BaixarTitulo(Id)`; o grupo c usa o novo em uFrmFinanceiro.
- `uFuncoes.Aliquota` passa a delegar a `uCalculoPedido.AliquotaUF`. `Processa` não é mais usada fora de uFuncoes: o grupo d pode removê-la.
- `GravarPedido` (grupo b) NÃO usa mais uGlobais: devolve o id; quem chama (tela de pedido e caixa, grupo c) faz `gPedidoAtual := GravarPedido(...)`.
- Quem precisar mudar assinatura usada por outro grupo avisa no relatório final em vez de mudar.

## Grupos e o que corrigir
(a) `src/cadastros`: uCliente (except vazio, SQL montado, validar nome vazio e limite negativo), uCupom (2 except, 4 SQL, uGlobais, desconto entre 0 e 100),
uFornecedor, uFuncionario (2 except, 6 SQL, uGlobais, senha fixa, validar nome e salário, senha em texto puro: não grave senha default no código),
uPontoCaixa, uTransportadora (2 except, 4 SQL, uGlobais), uProduto (método de 32 linhas, validar preço/custo/estoque), uCampanha (validar desconto 0-100, datas, produto),
uContaPagar (validar valor, vencimento, pago).
(b) `src/vendas` e `src/fiscal`: uDevolucao (except, uGlobais, conferir que produto/qtd foi vendido no pedido), uConsultaPedido (except, SQL, CancelarPedido estorna estoque e título),
uPedido (sem uGlobais, validar e gravar em lote/transação, recalcular), uNotaFiscal (except engolido, UF de origem fixa 'SP'), uImpostos (método de 29 linhas, pedido inexistente/sem itens, nota duplicada),
uICMS (duplica a alíquota: remover ou unificar), uComissao (SQL montado; filtrar vendedor e excluir CANCELADO só se isso não mudar o teste), uPromocao (promoção fixa no código).
(c) `src/telas`: uFrmPedido (uGlobais, método de 52 linhas, validar qtd, bloquear pedido acima do limite de crédito e sem estoque), uFrmFrenteCaixa (uGlobais, cliente 6 fixo, validar qtd e estoque),
uFrmPrincipal (uGlobais, método de 44 linhas, unit de 299 linhas), uFrmClientesCad (uGlobais), uFrmProdutoCad (35 linhas), uFrmRelatorios (35 linhas), uFrmFinanceiro (juros calculados na tela e BaixarTitulo sem valor).
(d) `src/comum`, `src/estoque`, `src/financeiro`, `src/relatorios`: uFuncoes (2 except, SQL, uGlobais/gAux, método de 40 linhas), uBanco_Estrutura (método de 295 linhas: dividir mantendo o SQL idêntico, mesma ordem),
uConexao (método de 37 linhas, lote), uInventario (except, uGlobais), uContasReceber (except), uExportaCSV (except), uRelVendas (SQL montado, método de 43 linhas),
uRelDesenho (método de 87 linhas), uRelCatalogo (método de 54 linhas), uRelClientes e uRelEstoque (cópia entre si).
