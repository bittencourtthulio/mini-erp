# Revisão do ciclo 6

Base: `mapa/plano.md`, `git diff --ignore-space-at-eol -- src`, `git status --short`, as units novas (uCalculoPedido, uGraficoPainel,
uBanco_Dados, uBanco_Dados2, uRelBase, uRelDefinicoes, uRelMontagem, uRelDesenhoBase, uRelTabela) e `testes/atual.txt` x `testes/esperado.txt`
(testes.exe compilado às 13:04:48, depois do último .pas alterado às 13:04:32).

## Itens que reprovam

1. **src/cadastros/uFuncionario.pas (arquivo inteiro) e src/vendas/uPromocao.pas (arquivo inteiro)**: os fins de linha passaram de CRLF para LF.
   O `git diff --stat` mostra 153 linhas mudadas em um arquivo de 93 e 54 em um de 30 (com `--ignore-space-at-eol` caem para 87 e 18), e o git avisa
   "LF will be replaced by CRLF". O plano exige CRLF nos .pas e proíbe diff com o arquivo inteiro mudado.
   A unit nova `src/telas/uGraficoPainel.pas` também foi gravada só com LF.
2. **Codificação dos seis arquivos Windows-1252**: 4 dos 6 ficaram válidos em UTF-8 (sem nenhum byte > 127). São
   `src/cadastros/uCliente.pas` (o comentário "atenção" saiu), `src/fiscal/uImpostos.pas` (os comentários com "cálculo/só/será" foram reescritos sem acento),
   `src/relatorios/uRelVendas.pas` (o comentário "cópia" saiu) e `src/telas/uFrmPedido.pas` (os comentários "NÃO/grátis" saíram).
   Nenhum texto foi corrompido e o CRLF foi mantido. Mesmo assim, o critério da revisão pede que esses arquivos continuem inválidos em UTF-8.
   uFuncoes e uContasReceber continuam em cp1252.

## Pontos conferidos (OK) e observações

3. Senha MD5 (uFuncionario.pas:37-43 e 58-68): nenhuma tela ou login compara senha (o grep por `senha` só encontra o cadastro).
   `uFrmFuncionarioCad.pas:64` carrega o hash no campo, e o `JaEhHash` impede que ele seja recalculado. Os dados de partida em
   `uBanco_Estrutura.pas:130-132` continuam com senha em texto puro ('1234', 'abc'), o que não bate com a regra nova.
   Não dá para corrigir isso sem mudar o SQL "idêntico" do banco: precisa de decisão. Observação: uma senha digitada com 32 caracteres hex minúsculos é gravada sem hash.
4. uPromocao: troca da regra fixa (25/11 em diante: produto 3 com -10% e produto 4 com -R$20) pela tabela campanhas (percentual máximo vigente).
   É uma mudança de regra, autorizada pelo plano ("promoção fixa no código"). `PrecoPromocional` não é chamada em nenhum lugar do src, então não há efeito em tela ou teste.
5. `BaixarTitulo(Id, ValorPago)` (uContasReceber.pas:38-51) valida o valor e o título e faz baixa total ou parcial. `uFrmFinanceiro.pas:801-821` usa a versão
   nova com o valor com juros, que é sempre maior ou igual ao aberto, então a baixa é total. A sobrecarga antiga `BaixarTitulo(Id)` continua existindo. O except vazio de `GerarTitulo` foi removido.
6. GravarPedido (uPedido.pas) ignora os totais recebidos e recalcula com `PrecoProduto` e `CalcularPedido`, a mesma conta da tela. Grava em lote com rollback e devolve o id.
   Os parâmetros continuam na assinatura (o comentário avisa). No teste, "pedido gravado" e "título" ficaram iguais ao esperado.
7. uFrmPedido bloqueia o fechamento acima do limite e não adiciona item sem estoque (conta inclusive o que já está na grade), como manda o plano.
   Nenhum caso de teste mudou na tela, no estoque ou no limite. `CarregarCombo` continua pondo ItemIndex := 0.
8. uFrmPrincipal.pas:101: o texto fixo 'Conectado como ADMIN' tem hoje o mesmo efeito, porque `gUsuario` só recebe 'ADMIN' em uGlobais.pas:29 e não existe login.
   Mas é texto fixo, e não parâmetro ou campo como diz o plano: se surgir login, o rótulo vai mentir. É dívida, não bloqueia.
9. uICMS vazia: a `AliquotaInterestadual` removida não era usada (grep). A unit ainda está em erp.lpi:43. `uFuncoes.Aliquota` delega a `AliquotaUF`, que tem os mesmos valores (SP/MG 18%, RJ 20%, outras 12%).
10. Divisão do uBanco_Estrutura: 276 chamadas `Executar(` antes. Agora são 104 + 88 + 84 = 276. Comparei as instruções em ordem
    (CriarTabelas1..CriarCadastros4, CriarDadosVendas, CriarDadosVendas2, CriarPagar): a sequência é idêntica.
11. Refatorações de relatórios e telas (uRelCatalogo, uRelDefinicoes, uRelMontagem, uRelDesenho, uRelTabela, uRelBase, uFrmRelatorios, uGraficoPainel, uConexao, uFrmProdutoCad):
    comparei as instruções antes e depois e não encontrei ramo nem efeito perdido.
12. Erros engolidos: todos os `except` vazios de src foram removidos (cadastros, uFuncoes, uInventario, uExportaCSV, uNotaFiscal, uConsultaPedido, uDevolucao).
    Não ficou nenhum `except` que devolve sucesso. SQL montado: os filtros agora usam QuotedStr.
13. Atenção (decisão de negócio): `CancelarPedido` (uConsultaPedido.pas) apaga de `receber` inclusive título já pago (pago=1), e com isso some o registro do recebimento.
    Confirmar se o estorno deveria se limitar aos títulos em aberto.
14. Os efeitos colaterais removidos (gFlag em uDevolucao, gUF/gTipoCliente em uFuncoes, gClienteAtual nas telas, gTotal/gDesconto no caixa) não têm leitores no src nem nos testes.
15. Testes: só mudaram nota fiscal, orçamento e relatório de vendas, como o plano previa.

## Veredito: REPROVADO
O motivo são os itens 1 e 2 (CRLF trocado por LF em uFuncionario/uPromocao/uGraficoPainel; 4 dos 6 arquivos cp1252 agora válidos em UTF-8).
A lógica está correta. Depois de corrigir os fins de linha (e de decidir o que fazer com a codificação), dá para aprovar.
