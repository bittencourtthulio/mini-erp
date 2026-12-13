program erp;

{$mode delphi}{$H+}

uses
  {$IFDEF UNIX}cthreads, cwstring,{$ENDIF}
  Interfaces, Forms,
  uConfig, uAparencia, uFrmPrincipal, uFrmClientes, uFrmClientesCad, uFrmFichaCliente, uFrmPedido, uFrmFinanceiro, uFrmSimuladorParcelas, uFrmAgendaVencimentos, uFrmFechamentoCaixa, uFrmEstoque, uFrmProduto, uFrmFichaProduto, uFrmConsultaPreco, uFrmPromocoesHoje, uFrmProdutoCad, uFrmFornecedor, uFrmFornecedorCad, uFrmFichaFornecedor, uFrmVendedor, uFrmVendedorCad, uFrmTransportadora, uFrmTransportadoraCad, uFrmCategoria, uFrmCategoriaCad, uFrmMarca, uFrmMarcaCad, uFrmUnidadeMedida, uFrmUnidadeMedidaCad, uFrmFormaPagamento, uFrmFormaPagamentoCad, uFrmCondicaoPagamento, uFrmCondicaoPagamentoCad, uFrmCidade, uFrmCidadeCad, uFrmBanco, uFrmBancoCad, uFrmLoja, uFrmLojaCad, uFrmPontoCaixa, uFrmPontoCaixaCad, uFrmSituacaoCaixas, uFrmFuncionario, uFrmFuncionarioCad, uFrmCentroCusto, uFrmCentroCustoCad, uFrmCampanha, uFrmCampanhaCad, uFrmCupom, uFrmCupomCad, uFrmTabelaPreco, uFrmTabelaPrecoCad, uFrmMotivoDevolucao, uFrmMotivoDevolucaoCad, uFrmContaPagar, uFrmContaPagarCad, uFrmCadastros, uFrmFrenteCaixa, uFrmPedidos, uFrmCompras, uFrmSugestaoCompra, uFrmDevolucoes, uFrmRelatorios,
  uRelDescontosVendedor, uRelFreteMes, uRelDevolucoesProduto, uRelPagarFornecedor, uRelLimiteCredito, uRelVendasEstado, uRelEvolucaoCusto;

begin
  Application.Initialize;
  ForcarTemaClaro;
  Application.CreateForm(TFrmPrincipal, FrmPrincipal);
  Application.CreateForm(TFrmClientes, FrmClientes);
  Application.CreateForm(TFrmClientesCad, FrmClientesCad);
  Application.CreateForm(TFrmFichaCliente, FrmFichaCliente);
  Application.CreateForm(TFrmPedido, FrmPedido);
  Application.CreateForm(TFrmFinanceiro, FrmFinanceiro);
  Application.CreateForm(TFrmSimuladorParcelas, FrmSimuladorParcelas);
  Application.CreateForm(TFrmAgendaVencimentos, FrmAgendaVencimentos);
  Application.CreateForm(TFrmFechamentoCaixa, FrmFechamentoCaixa);
  Application.CreateForm(TFrmEstoque, FrmEstoque);
  Application.CreateForm(TFrmProduto, FrmProduto);
  Application.CreateForm(TFrmFichaProduto, FrmFichaProduto);
  Application.CreateForm(TFrmConsultaPreco, FrmConsultaPreco);
  Application.CreateForm(TFrmPromocoesHoje, FrmPromocoesHoje);
  Application.CreateForm(TFrmProdutoCad, FrmProdutoCad);
  Application.CreateForm(TFrmFornecedor, FrmFornecedor);
  Application.CreateForm(TFrmFornecedorCad, FrmFornecedorCad);
  Application.CreateForm(TFrmFichaFornecedor, FrmFichaFornecedor);
  Application.CreateForm(TFrmVendedor, FrmVendedor);
  Application.CreateForm(TFrmVendedorCad, FrmVendedorCad);
  Application.CreateForm(TFrmTransportadora, FrmTransportadora);
  Application.CreateForm(TFrmTransportadoraCad, FrmTransportadoraCad);
  Application.CreateForm(TFrmCategoria, FrmCategoria);
  Application.CreateForm(TFrmCategoriaCad, FrmCategoriaCad);
  Application.CreateForm(TFrmMarca, FrmMarca);
  Application.CreateForm(TFrmMarcaCad, FrmMarcaCad);
  Application.CreateForm(TFrmUnidadeMedida, FrmUnidadeMedida);
  Application.CreateForm(TFrmUnidadeMedidaCad, FrmUnidadeMedidaCad);
  Application.CreateForm(TFrmFormaPagamento, FrmFormaPagamento);
  Application.CreateForm(TFrmFormaPagamentoCad, FrmFormaPagamentoCad);
  Application.CreateForm(TFrmCondicaoPagamento, FrmCondicaoPagamento);
  Application.CreateForm(TFrmCondicaoPagamentoCad, FrmCondicaoPagamentoCad);
  Application.CreateForm(TFrmCidade, FrmCidade);
  Application.CreateForm(TFrmCidadeCad, FrmCidadeCad);
  Application.CreateForm(TFrmBanco, FrmBanco);
  Application.CreateForm(TFrmBancoCad, FrmBancoCad);
  Application.CreateForm(TFrmLoja, FrmLoja);
  Application.CreateForm(TFrmLojaCad, FrmLojaCad);
  Application.CreateForm(TFrmPontoCaixa, FrmPontoCaixa);
  Application.CreateForm(TFrmPontoCaixaCad, FrmPontoCaixaCad);
  Application.CreateForm(TFrmSituacaoCaixas, FrmSituacaoCaixas);
  Application.CreateForm(TFrmFuncionario, FrmFuncionario);
  Application.CreateForm(TFrmFuncionarioCad, FrmFuncionarioCad);
  Application.CreateForm(TFrmCentroCusto, FrmCentroCusto);
  Application.CreateForm(TFrmCentroCustoCad, FrmCentroCustoCad);
  Application.CreateForm(TFrmCampanha, FrmCampanha);
  Application.CreateForm(TFrmCampanhaCad, FrmCampanhaCad);
  Application.CreateForm(TFrmCupom, FrmCupom);
  Application.CreateForm(TFrmCupomCad, FrmCupomCad);
  Application.CreateForm(TFrmTabelaPreco, FrmTabelaPreco);
  Application.CreateForm(TFrmTabelaPrecoCad, FrmTabelaPrecoCad);
  Application.CreateForm(TFrmMotivoDevolucao, FrmMotivoDevolucao);
  Application.CreateForm(TFrmMotivoDevolucaoCad, FrmMotivoDevolucaoCad);
  Application.CreateForm(TFrmContaPagar, FrmContaPagar);
  Application.CreateForm(TFrmContaPagarCad, FrmContaPagarCad);
  Application.CreateForm(TFrmCadastros, FrmCadastros);
  Application.CreateForm(TFrmFrenteCaixa, FrmFrenteCaixa);
  Application.CreateForm(TFrmPedidos, FrmPedidos);
  Application.CreateForm(TFrmCompras, FrmCompras);
  Application.CreateForm(TFrmSugestaoCompra, FrmSugestaoCompra);
  Application.CreateForm(TFrmDevolucoes, FrmDevolucoes);
  Application.CreateForm(TFrmRelatorios, FrmRelatorios);
  Application.Run;
end.
