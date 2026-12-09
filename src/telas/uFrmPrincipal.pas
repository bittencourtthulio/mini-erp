unit uFrmPrincipal;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmPrincipal = class(TForm)
    pnlLado: TPanel;
    lblMarca: TLabel;
    lblSistema: TLabel;
    mnuInicio: TPanel;
    grpCaixa: TLabel;
    mnuCaixa: TPanel;
    mnuPedido: TPanel;
    mnuPedidos: TPanel;
    mnuDevolucoes: TPanel;
    grpClientes: TLabel;
    mnuClientes: TPanel;
    mnuProdutos: TPanel;
    mnuFornecedores: TPanel;
    mnuCadastros: TPanel;
    grpCompras: TLabel;
    mnuCompras: TPanel;
    mnuEstoque: TPanel;
    mnuFinanceiro: TPanel;
    mnuRelatorios: TPanel;
    shpAtivo: TShape;
    lblUsuario: TLabel;
    pnlArea: TPanel;
    pnlCabecalho: TPanel;
    lblPagina: TLabel;
    lblData: TLabel;
    btnNovoPedido: TPanel;
    pnlPainel: TPanel;
    crdVendas: TPanel;
    crdVendasTitulo: TLabel;
    crdVendasValor: TLabel;
    crdVendasNota: TLabel;
    crdReceber: TPanel;
    crdReceberTitulo: TLabel;
    crdReceberValor: TLabel;
    crdReceberNota: TLabel;
    crdPagar: TPanel;
    crdPagarTitulo: TLabel;
    crdPagarValor: TLabel;
    crdPagarNota: TLabel;
    crdEstoque: TPanel;
    crdEstoqueTitulo: TLabel;
    crdEstoqueValor: TLabel;
    crdEstoqueNota: TLabel;
    pnlGrafico: TPanel;
    lblGrafico: TLabel;
    pbGrafico: TPaintBox;
    pnlRepor: TPanel;
    lblRepor: TLabel;
    grdRepor: TStringGrid;
    pnlUltimos: TPanel;
    lblUltimos: TLabel;
    grdUltimos: TStringGrid;
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure pbGraficoPaint(Sender: TObject);
    procedure mnuInicioClick(Sender: TObject);
    procedure mnuCaixaClick(Sender: TObject);
    procedure mnuPedidoClick(Sender: TObject);
    procedure mnuPedidosClick(Sender: TObject);
    procedure mnuDevolucoesClick(Sender: TObject);
    procedure mnuClientesClick(Sender: TObject);
    procedure mnuProdutosClick(Sender: TObject);
    procedure mnuFornecedoresClick(Sender: TObject);
    procedure mnuCadastrosClick(Sender: TObject);
    procedure mnuComprasClick(Sender: TObject);
    procedure mnuEstoqueClick(Sender: TObject);
    procedure mnuFinanceiroClick(Sender: TObject);
    procedure mnuRelatoriosClick(Sender: TObject);
  private
    FVeu: TForm;
    procedure Marcar(Item: TPanel);
    procedure Abrir(Janela: TForm; Item: TPanel);
    procedure AtualizarPainel;
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

uses
  uConexao, uGraficoPainel, uFrmFrenteCaixa, uFrmPedido, uFrmPedidos, uFrmDevolucoes, uFrmClientes, uFrmProduto, uFrmFornecedor, uFrmCadastros, uFrmCompras, uFrmEstoque, uFrmFinanceiro, uFrmRelatorios;

{$R *.lfm}

procedure TFrmPrincipal.FormShow(Sender: TObject);
begin
  Conectar;
  WindowState := wsMaximized;
  lblUsuario.Caption := 'Conectado como ADMIN';
  lblData.Caption := FormatDateTime('dd/mm/yyyy', Date) + '   Matriz';
  AtualizarPainel;
  FormResize(nil);
end;

procedure TFrmPrincipal.FormResize(Sender: TObject);
var a: TAreasPainel;
begin
  lblUsuario.Top := pnlLado.ClientHeight - 40;
  btnNovoPedido.Left := pnlCabecalho.ClientWidth - btnNovoPedido.Width - 24;
  a.Painel := pnlPainel; a.Repor := pnlRepor; a.Grafico := pnlGrafico; a.Ultimos := pnlUltimos;
  a.PB := pbGrafico; a.GrdRepor := grdRepor; a.GrdUltimos := grdUltimos;
  a.Cartoes[0] := crdVendas; a.Cartoes[1] := crdReceber; a.Cartoes[2] := crdPagar; a.Cartoes[3] := crdEstoque;
  PosicionarPainel(a);
end;

procedure TFrmPrincipal.pbGraficoPaint(Sender: TObject);
begin
  DesenharGraficoPedidos(pbGrafico);
end;

procedure TFrmPrincipal.mnuInicioClick(Sender: TObject);
begin
  Marcar(mnuInicio);
  AtualizarPainel;
end;

procedure TFrmPrincipal.mnuCaixaClick(Sender: TObject);
begin
  Abrir(FrmFrenteCaixa, mnuCaixa);
end;

procedure TFrmPrincipal.mnuPedidoClick(Sender: TObject);
begin
  Abrir(FrmPedido, mnuPedido);
end;

procedure TFrmPrincipal.mnuPedidosClick(Sender: TObject);
begin
  Abrir(FrmPedidos, mnuPedidos);
end;

procedure TFrmPrincipal.mnuDevolucoesClick(Sender: TObject);
begin
  Abrir(FrmDevolucoes, mnuDevolucoes);
end;

procedure TFrmPrincipal.mnuClientesClick(Sender: TObject);
begin
  Abrir(FrmClientes, mnuClientes);
end;

procedure TFrmPrincipal.mnuProdutosClick(Sender: TObject);
begin
  Abrir(FrmProduto, mnuProdutos);
end;

procedure TFrmPrincipal.mnuFornecedoresClick(Sender: TObject);
begin
  Abrir(FrmFornecedor, mnuFornecedores);
end;

procedure TFrmPrincipal.mnuCadastrosClick(Sender: TObject);
begin
  Abrir(FrmCadastros, mnuCadastros);
end;

procedure TFrmPrincipal.mnuComprasClick(Sender: TObject);
begin
  Abrir(FrmCompras, mnuCompras);
end;

procedure TFrmPrincipal.mnuEstoqueClick(Sender: TObject);
begin
  Abrir(FrmEstoque, mnuEstoque);
end;

procedure TFrmPrincipal.mnuFinanceiroClick(Sender: TObject);
begin
  Abrir(FrmFinanceiro, mnuFinanceiro);
end;

procedure TFrmPrincipal.mnuRelatoriosClick(Sender: TObject);
begin
  Abrir(FrmRelatorios, mnuRelatorios);
end;

procedure TFrmPrincipal.Marcar(Item: TPanel);
begin
  shpAtivo.Top := Item.Top;
  shpAtivo.BringToFront;
end;

// abre a tela em modal, escurecendo o fundo
procedure TFrmPrincipal.Abrir(Janela: TForm; Item: TPanel);
begin
  Marcar(Item);
  try
    AbrirModalComVeu(Self, FVeu, Janela);
  finally
    Marcar(mnuInicio);
    AtualizarPainel;
  end;
end;

procedure TFrmPrincipal.AtualizarPainel;
var c: TCartoes;
begin
  c.Vendas := crdVendasValor; c.VendasNota := crdVendasNota;
  c.Receber := crdReceberValor; c.ReceberNota := crdReceberNota;
  c.Pagar := crdPagarValor; c.PagarNota := crdPagarNota;
  c.Estoque := crdEstoqueValor; c.EstoqueNota := crdEstoqueNota;
  c.GrdRepor := grdRepor; c.GrdUltimos := grdUltimos;
  AtualizarCartoes(c);
  pbGrafico.Invalidate;
end;

end.
