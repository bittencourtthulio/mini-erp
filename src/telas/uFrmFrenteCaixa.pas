unit uFrmFrenteCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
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
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmFrenteCaixa: TFrmFrenteCaixa;

implementation

uses
  uGlobais, uConexao, uCombos, uFuncoes, uFormatacao, uPedido, uVendaCaixa;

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

procedure TFrmFrenteCaixa.btnAddClick(Sender: TObject);
var id, r: Integer; qtd: Double;
begin
  id := IdDoCombo(cboProduto);
  qtd := StrToFloatDef(edtQtd.Text, 1);
  r := grd.RowCount;
  grd.RowCount := r + 1;
  grd.FixedRows := 1;
  grd.Cells[0, r] := IntToStr(id);
  grd.Cells[1, r] := cboProduto.Text;
  grd.Cells[2, r] := FloatToStr(qtd);
  grd.Cells[3, r] := FormatFloat('0.00', PrecoProduto(id));
  grd.Cells[4, r] := FormatFloat('0.00', PrecoProduto(id) * qtd);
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

procedure TFrmFrenteCaixa.cboFormaChange(Sender: TObject);
var i: Integer; sub: Double;
begin
  sub := 0;
  for i := 1 to grd.RowCount - 1 do
    sub := sub + StrToFloatDef(grd.Cells[4, i], 0);
  gDesconto := DescontoCaixa(cboForma.Text, sub);
  gTotal := sub - gDesconto;
  lblTotal.Caption := Dinheiro(gTotal);
  lblDesc.Caption := 'Desconto: ' + Dinheiro(gDesconto);
end;

procedure TFrmFrenteCaixa.btnFinalizarClick(Sender: TObject);
var
  i: Integer; itens: array of Integer; qtds: array of Double;
begin
  if grd.RowCount < 2 then
  begin
    ShowMessage('Nenhum item na venda.');
    Exit;
  end;
  SetLength(itens, grd.RowCount - 1);
  SetLength(qtds, grd.RowCount - 1);
  for i := 1 to grd.RowCount - 1 do
  begin
    itens[i - 1] := StrToInt(grd.Cells[0, i]);
    qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
  end;
  cboFormaChange(nil);
  // cliente 6 = consumidor final (fixo)
  GravarPedido(6, itens, qtds, gTotal + gDesconto, gDesconto, 0, 0, gTotal);
  Executar('update pedidos set forma_id=' + IntToStr(IdDoCombo(cboForma)) + ', vendedor_id=' +
    IntToStr(IdDoCombo(cboVendedor)) + ' where id=' + IntToStr(gPedidoAtual));
  btnLimparClick(nil);
  lblDesc.Caption := 'Venda ' + IntToStr(gPedidoAtual) + ' registrada';
end;

procedure TFrmFrenteCaixa.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFrenteCaixa.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).BevelOuter := bvLowered;
end;

procedure TFrmFrenteCaixa.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).BevelOuter := bvNone;
end;

procedure TFrmFrenteCaixa.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  Botao: TPanel;
begin
  if Shift <> [] then Exit;
  case Key of
    VK_F4: Botao := btnFinalizar;
    VK_F6: Botao := btnLimpar;
    VK_ESCAPE: Botao := btnVoltar;
    VK_DELETE:
      begin
        if ActiveControl <> grd then Exit;
        Botao := btnRemover;
      end;
    VK_RETURN:
      if ActiveControl = edtQtd then
        Botao := btnAdd
      else if (ActiveControl = btnAdd) or (ActiveControl = btnFinalizar) or
              (ActiveControl = btnRemover) or (ActiveControl = btnLimpar) or
              (ActiveControl = btnVoltar) then
        Botao := TPanel(ActiveControl)
      else
        Exit;
  else
    Exit;
  end;
  Key := 0;
  Botao.OnClick(Botao);
end;

end.
