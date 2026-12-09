unit uFrmPedido;

// Arquivo em Windows-1252: não regrave em UTF-8.

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType, uCalculoPedido;

type
  TIntArray = array of Integer;
  TDblArray = array of Double;

  TFrmPedido = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    cboCliente: TComboBox;
    l2: TLabel;
    cboProduto: TComboBox;
    l3: TLabel;
    edtQtd: TEdit;
    btnAdd: TPanel;
    grd: TStringGrid;
    pnlTotais: TPanel;
    lblResumoPedido: TLabel;
    memTotais: TMemo;
    pnlRodape: TPanel;
    btnFechar: TPanel;
    btnNota: TPanel;
    btnLimpar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
    procedure btnNotaClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    function QtdNoPedido(ProdutoId: Integer): Double;
    function QtdDaTela: Double;
    procedure AdicionarLinha(ProdutoId: Integer; Qtd: Double);
    function LerItens(out Itens: TIntArray; out Qtds: TDblArray): Double;
    procedure MostrarTotais(const T: TTotaisPedido);
  end;

var
  FrmPedido: TFrmPedido;

implementation

uses
  uGlobais, uConexao, uCombos, uFuncoes, uPedido, uNotaFiscal;

{$R *.lfm}

procedure TFrmPedido.FormShow(Sender: TObject);
begin
  CarregarCombo(cboCliente, 'select id, nome from clientes order by id');
  CarregarCombo(cboProduto, 'select id, nome from produtos order by id');
  edtQtd.Text := '1';
  btnLimparClick(nil);
end;

procedure TFrmPedido.btnLimparClick(Sender: TObject);
begin
  grd.RowCount := 1;
  grd.ColCount := 5;
  grd.FixedRows := 0;
  grd.Cells[0, 0] := 'Cod'; grd.Cells[1, 0] := 'Produto'; grd.Cells[2, 0] := 'Qtd';
  grd.Cells[3, 0] := 'Preco'; grd.Cells[4, 0] := 'Valor';
  grd.ColWidths[0] := 60; grd.ColWidths[1] := 320; grd.ColWidths[2] := 70; grd.ColWidths[3] := 110; grd.ColWidths[4] := 110;
  memTotais.Clear;
  gPedidoAtual := 0;
end;

// quantidade do produto ja lancada na grade
function TFrmPedido.QtdNoPedido(ProdutoId: Integer): Double;
var i: Integer;
begin
  Result := 0;
  for i := 1 to grd.RowCount - 1 do
    if StrToIntDef(grd.Cells[0, i], 0) = ProdutoId then
      Result := Result + StrToFloatDef(grd.Cells[2, i], 0);
end;

// quantidade digitada; 0 quando invalida (zero, negativa ou texto)
function TFrmPedido.QtdDaTela: Double;
begin
  Result := StrToFloatDef(Trim(edtQtd.Text), 0);
  if Result < 0 then
    Result := 0;
end;

procedure TFrmPedido.AdicionarLinha(ProdutoId: Integer; Qtd: Double);
var r: Integer; preco: Double;
begin
  preco := PrecoProduto(ProdutoId);
  r := grd.RowCount;
  grd.RowCount := r + 1;
  grd.FixedRows := 1;
  grd.Cells[0, r] := IntToStr(ProdutoId);
  grd.Cells[1, r] := cboProduto.Text;
  grd.Cells[2, r] := FloatToStr(Qtd);
  grd.Cells[3, r] := FormatFloat('0.00', preco);
  grd.Cells[4, r] := FormatFloat('0.00', preco * Qtd);
end;

procedure TFrmPedido.btnAddClick(Sender: TObject);
var id: Integer; qtd: Double;
begin
  if cboProduto.ItemIndex < 0 then
  begin
    ShowMessage('Selecione um produto.');
    Exit;
  end;
  id := PtrInt(cboProduto.Items.Objects[cboProduto.ItemIndex]);
  qtd := QtdDaTela;
  if qtd <= 0 then
  begin
    ShowMessage('Quantidade invalida: informe um valor maior que zero.');
    Exit;
  end;
  if not TemEstoque(id, qtd + QtdNoPedido(id)) then
  begin
    ShowMessage('Estoque insuficiente: item nao adicionado.');
    Exit;
  end;
  AdicionarLinha(id, qtd);
end;

// le a grade e devolve o subtotal
function TFrmPedido.LerItens(out Itens: TIntArray; out Qtds: TDblArray): Double;
var i: Integer;
begin
  SetLength(Itens, grd.RowCount - 1);
  SetLength(Qtds, grd.RowCount - 1);
  Result := 0;
  for i := 1 to grd.RowCount - 1 do
  begin
    Itens[i - 1] := StrToInt(grd.Cells[0, i]);
    Qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
    Result := Result + Qtds[i - 1] * PrecoProduto(Itens[i - 1]);
  end;
end;

procedure TFrmPedido.MostrarTotais(const T: TTotaisPedido);
begin
  memTotais.Lines.Text :=
    'Pedido no. ' + IntToStr(gPedidoAtual) + LineEnding +
    'Subtotal: ' + Formata1(T.Subtotal) + LineEnding +
    'Desconto: ' + Formata1(T.Desconto) + LineEnding +
    'Imposto:  ' + Formata1(T.Imposto) + LineEnding +
    'Frete:    ' + Formata1(T.Frete) + LineEnding +
    'TOTAL:    ' + Formata1(T.Total);
end;

procedure TFrmPedido.btnFecharClick(Sender: TObject);
var
  cli: Integer; t: TTotaisPedido; itens: TIntArray; qtds: TDblArray;
begin
  if grd.RowCount < 2 then
  begin
    ShowMessage('Pedido sem itens.');
    Exit;
  end;
  if cboCliente.ItemIndex < 0 then
  begin
    ShowMessage('Selecione o cliente.');
    Exit;
  end;
  cli := PtrInt(cboCliente.Items.Objects[cboCliente.ItemIndex]);
  t.Subtotal := LerItens(itens, qtds);
  t := CalcularPedido(PegaTipo(cli), PegaUF(cli), t.Subtotal);
  if LimiteDisponivel(cli) < t.Total then
  begin
    ShowMessage('Cliente acima do limite de credito: pedido nao gravado.');
    Exit;
  end;
  // uGlobais fica no uses so por causa de gPedidoAtual, lido por testes/testes.lpr
  gPedidoAtual := GravarPedido(cli, itens, qtds, t.Subtotal, t.Desconto, t.Imposto, t.Frete, t.Total);
  MostrarTotais(t);
end;

procedure TFrmPedido.btnNotaClick(Sender: TObject);
begin
  if gPedidoAtual = 0 then
    ShowMessage('Feche o pedido antes.')
  else
    memTotais.Lines.Add(EmitirNota(gPedidoAtual));
end;

procedure TFrmPedido.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmPedido.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
