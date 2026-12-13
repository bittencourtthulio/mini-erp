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
    btnConsultaPreco: TPanel;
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
    procedure btnConsultaPrecoClick(Sender: TObject);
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
  uGlobais, uConexao, uFormatacao, uPainel, uFrmFrenteCaixa, uFrmPedido, uFrmPedidos, uFrmDevolucoes, uFrmClientes, uFrmProduto, uFrmConsultaPreco, uFrmFornecedor, uFrmCadastros, uFrmCompras, uFrmEstoque, uFrmFinanceiro, uFrmRelatorios;

{$R *.lfm}

procedure TFrmPrincipal.FormShow(Sender: TObject);
begin
  Conectar;
  WindowState := wsMaximized;
  lblUsuario.Caption := 'Conectado como ' + gUsuario;
  lblData.Caption := FormatDateTime('dd/mm/yyyy', Date) + '   Matriz';
  AtualizarPainel;
  FormResize(nil);
end;

procedure TFrmPrincipal.FormResize(Sender: TObject);
var
  larg, alt, w, i, meio: Integer;
  cartoes: array[0..3] of TPanel;
begin
  larg := pnlPainel.ClientWidth;
  alt := pnlPainel.ClientHeight;
  lblUsuario.Top := pnlLado.ClientHeight - 40;
  btnNovoPedido.Left := pnlCabecalho.ClientWidth - btnNovoPedido.Width - 24;
  btnConsultaPreco.Left := btnNovoPedido.Left - btnConsultaPreco.Width - 12;
  cartoes[0] := crdVendas; cartoes[1] := crdReceber; cartoes[2] := crdPagar; cartoes[3] := crdEstoque;
  w := (larg - 24 * 2 - 16 * 3) div 4;
  for i := 0 to 3 do
    cartoes[i].SetBounds(24 + i * (w + 16), 24, w, 116);
  meio := (alt - 24 - 116 - 16 - 16 - 24) div 2;
  pnlRepor.SetBounds(larg - 24 - 420, 156, 420, meio);
  pnlGrafico.SetBounds(24, 156, larg - 24 * 2 - 420 - 16, meio);
  pnlUltimos.SetBounds(24, 156 + meio + 16, larg - 48, meio);
  pbGrafico.SetBounds(20, 52, pnlGrafico.Width - 40, meio - 68);
  grdRepor.SetBounds(20, 52, 380, meio - 68);
  grdUltimos.SetBounds(20, 52, pnlUltimos.Width - 40, meio - 68);
  AjustarColunas(grdRepor);
  AjustarColunas(grdUltimos);
  pbGrafico.Invalidate;
end;

procedure TFrmPrincipal.pbGraficoPaint(Sender: TObject);
var
  q: TSQLQuery; n, i, x, larg, passo, h, base: Integer; maximo, v: Double;
  valores: array[0..11] of Double; nomes: array[0..11] of string; s: string;
begin
  n := 0; maximo := 1;
  q := Consultar('select id, total from (select id, total from pedidos order by id desc limit 12) order by id');
  while not q.EOF do
  begin
    nomes[n] := 'Pedido ' + q.Fields[0].AsString;
    valores[n] := q.Fields[1].AsFloat;
    if valores[n] > maximo then maximo := valores[n];
    Inc(n);
    q.Next;
  end;
  q.Free;
  if n = 0 then Exit;
  with pbGrafico.Canvas do
  begin
    Font.Height := -12;
    base := pbGrafico.Height - 22;
    passo := pbGrafico.Width div n;
    larg := passo * 6 div 10;
    Pen.Color := $00E3E0D9;
    Line(0, base, pbGrafico.Width, base);
    for i := 0 to n - 1 do
    begin
      v := valores[i];
      h := Round((base - 24) * v / maximo);
      x := i * passo + (passo - larg) div 2;
      Pen.Style := psClear;
      Brush.Style := bsSolid;
      if i = n - 1 then Brush.Color := $001CA6EA else Brush.Color := $00534012;
      Rectangle(x, base - h, x + larg, base);
      Pen.Style := psSolid;
      Brush.Style := bsClear;
      Font.Color := $002C261B;
      s := FormatFloat('#,##0', v);
      TextOut(x + (larg - TextWidth(s)) div 2, base - h - 18, s);
      Font.Color := $007D7566;
      TextOut(x + (larg - TextWidth(nomes[i])) div 2, base + 5, nomes[i]);
    end;
  end;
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

procedure TFrmPrincipal.btnConsultaPrecoClick(Sender: TObject);
begin
  Abrir(FrmConsultaPreco, mnuProdutos);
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
var
  canto: TPoint;
begin
  Marcar(Item);
  if FVeu = nil then
  begin
    FVeu := TForm.CreateNew(Self);
    FVeu.BorderStyle := bsNone;
    FVeu.Color := clBlack;
    FVeu.AlphaBlend := True;
    FVeu.AlphaBlendValue := 120;
    FVeu.PopupMode := pmExplicit;
    FVeu.PopupParent := Self;
  end;
  canto := ClientToScreen(Point(0, 0));
  FVeu.SetBounds(canto.X, canto.Y, ClientWidth, ClientHeight);
  FVeu.Show;
  try
    Janela.PopupMode := pmExplicit;
    Janela.PopupParent := FVeu;
    Janela.ShowModal;
  finally
    FVeu.Hide;
    Marcar(mnuInicio);
    AtualizarPainel;
  end;
end;

procedure TFrmPrincipal.AtualizarPainel;
var mes: string; n: Integer;
begin
  mes := FormatDateTime('yyyy"-"mm', Date);
  crdVendasValor.Caption := Dinheiro(VendasDoMes(mes));
  crdVendasNota.Caption := 'Pedidos fechados neste mês';
  crdReceberValor.Caption := Dinheiro(TotalAReceber);
  crdReceberNota.Caption := 'Títulos em aberto';
  crdPagarValor.Caption := Dinheiro(TotalAPagar);
  crdPagarNota.Caption := 'Contas em aberto';
  n := ProdutosAbaixoDoMinimo;
  crdEstoqueValor.Caption := IntToStr(n);
  if n = 1 then crdEstoqueNota.Caption := 'produto precisa de compra'
  else crdEstoqueNota.Caption := 'produtos precisam de compra';
  PreencherGrade(grdRepor, 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo" from produtos where estoque < minimo');
  PreencherGrade(grdUltimos, SQLUltimosPedidos);
  pbGrafico.Invalidate;
end;

end.
