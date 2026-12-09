unit uFrmFrenteCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType, uCalculoPedido;

type
  TIntArray = array of Integer;
  TDblArray = array of Double;

  TFrmFrenteCaixa = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    cboProduto: TComboBox;
    l2: TLabel;
    edtQtd: TEdit;
    btnAdd: TPanel;
    grd: TStringGrid;
    pnlCaixa: TPanel;
    lblTotalRot: TLabel;
    lblTotal: TLabel;
    lblDesc: TLabel;
    lblForma: TLabel;
    cboForma: TComboBox;
    lblVend: TLabel;
    cboVendedor: TComboBox;
    pnlRodape: TPanel;
    btnFinalizar: TPanel;
    btnRemover: TPanel;
    btnLimpar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnAddClick(Sender: TObject);
    procedure btnRemoverClick(Sender: TObject);
    procedure cboFormaChange(Sender: TObject);
    procedure btnFinalizarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    function QtdNoPedido(ProdutoId: Integer): Double;
    function TotaisDaGrade: TTotaisPedido;
    function LerItens(out Itens: TIntArray; out Qtds: TDblArray): Boolean;
    procedure AdicionarLinha(ProdutoId: Integer; Qtd: Double);
  end;

var
  FrmFrenteCaixa: TFrmFrenteCaixa;

implementation

uses
  uConexao, uCombos, uFuncoes, uFormatacao, uPedido, uVendaCaixa;

{$R *.lfm}

procedure TFrmFrenteCaixa.FormShow(Sender: TObject);
begin
  CarregarCombo(cboProduto, 'select id, nome from produtos order by nome');
  CarregarCombo(cboForma, 'select id, nome from formas_pagamento order by id');
  CarregarCombo(cboVendedor, 'select id, nome from vendedores order by id');
  edtQtd.Text := '1';
  btnLimparClick(nil);
end;

procedure TFrmFrenteCaixa.btnLimparClick(Sender: TObject);
begin
  grd.RowCount := 1;
  grd.ColCount := 5;
  grd.FixedRows := 0;
  grd.Cells[0, 0] := 'Cod'; grd.Cells[1, 0] := 'Produto'; grd.Cells[2, 0] := 'Qtd';
  grd.Cells[3, 0] := 'Preco'; grd.Cells[4, 0] := 'Valor';
  grd.ColWidths[0] := 60; grd.ColWidths[1] := 320; grd.ColWidths[2] := 70; grd.ColWidths[3] := 110; grd.ColWidths[4] := 110;
  cboFormaChange(nil);
end;

// quantidade do produto ja lancada na grade
function TFrmFrenteCaixa.QtdNoPedido(ProdutoId: Integer): Double;
var i: Integer;
begin
  Result := 0;
  for i := 1 to grd.RowCount - 1 do
    if StrToIntDef(grd.Cells[0, i], 0) = ProdutoId then
      Result := Result + StrToFloatDef(grd.Cells[2, i], 0);
end;

procedure TFrmFrenteCaixa.AdicionarLinha(ProdutoId: Integer; Qtd: Double);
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

procedure TFrmFrenteCaixa.btnAddClick(Sender: TObject);
var id: Integer; qtd: Double;
begin
  id := IdDoCombo(cboProduto);
  qtd := StrToFloatDef(Trim(edtQtd.Text), 0);
  if (id <= 0) or (qtd <= 0) then
  begin
    ShowMessage('Informe o produto e uma quantidade maior que zero.');
    Exit;
  end;
  if not TemEstoque(id, qtd + QtdNoPedido(id)) then
  begin
    ShowMessage('Estoque insuficiente: item nao adicionado.');
    Exit;
  end;
  AdicionarLinha(id, qtd);
  cboFormaChange(nil);
end;

procedure TFrmFrenteCaixa.btnRemoverClick(Sender: TObject);
var i: Integer;
begin
  if (grd.Row < 1) or (grd.RowCount < 2) then Exit;
  for i := grd.Row to grd.RowCount - 2 do
    grd.Rows[i].Assign(grd.Rows[i + 1]);
  if grd.RowCount = 2 then
    grd.FixedRows := 0;
  grd.RowCount := grd.RowCount - 1;
  cboFormaChange(nil);
end;

function TFrmFrenteCaixa.TotaisDaGrade: TTotaisPedido;
var i: Integer; sub: Double;
begin
  sub := 0;
  for i := 1 to grd.RowCount - 1 do
    sub := sub + StrToFloatDef(grd.Cells[4, i], 0);
  Result := TotaisCaixa(sub);
end;

procedure TFrmFrenteCaixa.cboFormaChange(Sender: TObject);
var t: TTotaisPedido;
begin
  t := TotaisDaGrade;
  lblTotal.Caption := Dinheiro(t.Total);
  lblDesc.Caption := 'Desconto: ' + Dinheiro(t.Desconto);
end;

// le a grade; recusa quantidade invalida ou sem estoque
function TFrmFrenteCaixa.LerItens(out Itens: TIntArray; out Qtds: TDblArray): Boolean;
var i: Integer;
begin
  Result := False;
  SetLength(Itens, grd.RowCount - 1);
  SetLength(Qtds, grd.RowCount - 1);
  for i := 1 to grd.RowCount - 1 do
  begin
    Itens[i - 1] := StrToIntDef(grd.Cells[0, i], 0);
    Qtds[i - 1] := StrToFloatDef(grd.Cells[2, i], 0);
    if (Itens[i - 1] <= 0) or (Qtds[i - 1] <= 0) then
    begin
      ShowMessage('Quantidade invalida na linha ' + IntToStr(i) + '.');
      Exit;
    end;
    if not TemEstoque(Itens[i - 1], QtdNoPedido(Itens[i - 1])) then
    begin
      ShowMessage('Estoque insuficiente para ' + grd.Cells[1, i] + '.');
      Exit;
    end;
  end;
  Result := True;
end;

procedure TFrmFrenteCaixa.btnFinalizarClick(Sender: TObject);
var
  itens: TIntArray; qtds: TDblArray; t: TTotaisPedido; pedido: Integer;
begin
  if grd.RowCount < 2 then
  begin
    ShowMessage('Nenhum item na venda.');
    Exit;
  end;
  if not LerItens(itens, qtds) then
    Exit;
  t := TotaisDaGrade;
  pedido := GravarPedido(CLIENTE_CONSUMIDOR_FINAL, itens, qtds, t.Subtotal, t.Desconto, t.Imposto, t.Frete, t.Total);
  Executar('update pedidos set forma_id=' + IntToStr(IdDoCombo(cboForma)) + ', vendedor_id=' +
    IntToStr(IdDoCombo(cboVendedor)) + ' where id=' + IntToStr(pedido));
  btnLimparClick(nil);
  lblDesc.Caption := 'Venda ' + IntToStr(pedido) + ' registrada';
end;

procedure TFrmFrenteCaixa.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFrenteCaixa.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
