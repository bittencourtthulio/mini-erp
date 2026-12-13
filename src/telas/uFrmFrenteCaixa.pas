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
    lblCupom: TLabel;
    edtCupom: TEdit;
    btnAplicar: TPanel;
    lblRecebido: TLabel;
    edtRecebido: TEdit;
    lblTroco: TLabel;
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
    procedure btnAplicarClick(Sender: TObject);
    procedure edtRecebidoChange(Sender: TObject);
    procedure btnFinalizarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FCupom: string;
    FPercentualCupom: Double;
    function AplicarCupom: Boolean;
    function CalcularTroco(out Troco: Int64): Boolean;
  end;

var
  FrmFrenteCaixa: TFrmFrenteCaixa;

implementation

uses
  uGlobais, uConexao, uCombos, uFuncoes, uFormatacao, uPedido, uVendaCaixa, uCupom;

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
  FCupom := '';
  FPercentualCupom := 0;
  edtCupom.Clear;
  edtRecebido.Clear;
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

function TFrmFrenteCaixa.AplicarCupom: Boolean;
var
  Codigo: string;
  Percentual: Double;
begin
  Result := False;
  Codigo := Trim(edtCupom.Text);
  Percentual := 0;
  if Codigo <> '' then
    if not BuscarPercentualCupom(Codigo, Percentual) then
    begin
      ShowMessage('Cupom inexistente, vencido ou inválido. O total não foi alterado.');
      edtCupom.Text := FCupom;
      edtCupom.SetFocus;
      edtCupom.SelectAll;
      Exit;
    end;
  FCupom := Codigo;
  FPercentualCupom := Percentual;
  edtCupom.Text := FCupom;
  cboFormaChange(nil);
  Result := True;
end;

procedure TFrmFrenteCaixa.btnAplicarClick(Sender: TObject);
begin
  AplicarCupom;
end;

procedure TFrmFrenteCaixa.cboFormaChange(Sender: TObject);
var i: Integer; sub: Double;
begin
  sub := 0;
  for i := 1 to grd.RowCount - 1 do
    sub := sub + StrToFloatDef(grd.Cells[4, i], 0);
  gDesconto := DescontoCaixa(cboForma.Text, sub, FPercentualCupom);
  gTotal := sub - gDesconto;
  lblTotal.Caption := Dinheiro(gTotal);
  lblDesc.Caption := 'Desconto: ' + Dinheiro(gDesconto);
  if FCupom <> '' then
    lblDesc.Caption := lblDesc.Caption + ' (cupom ' + FloatToStr(FPercentualCupom) + '%)';
  lblRecebido.Visible := cboForma.Text = 'Dinheiro';
  edtRecebido.Visible := lblRecebido.Visible;
  lblTroco.Visible := lblRecebido.Visible;
  if not edtRecebido.Visible then edtRecebido.Clear;
  edtRecebidoChange(nil);
end;

function LerCentavos(const Texto: string; out Total: Int64): Boolean;
var
  S: string;
  I, Separador: Integer;
begin
  Result := False;
  Total := 0;
  S := Trim(Texto);
  if S = '' then Exit;
  Separador := 0;
  for I := 1 to Length(S) do
    if S[I] in [',', '.'] then
    begin
      if (Separador <> 0) or (I = 1) or (I = Length(S)) then Exit;
      Separador := I;
    end
    else if S[I] in ['0'..'9'] then
    begin
      // Limita a 15 algarismos em centavos para exibição com Dinheiro.
      if Total >= 100000000000000 then Exit;
      Total := Total * 10 + Ord(S[I]) - Ord('0');
    end
    else
      Exit;
  if Separador = 0 then
    Total := Total * 100
  else
    case Length(S) - Separador of
      1: Total := Total * 10;
      2: ;
      else Exit;
    end;
  Result := Total < 1000000000000000;
end;

function TFrmFrenteCaixa.CalcularTroco(out Troco: Int64): Boolean;
var
  Recebido: Int64;
begin
  Result := LerCentavos(edtRecebido.Text, Recebido);
  if Result then Troco := Recebido - Round(gTotal * 100);
end;

procedure TFrmFrenteCaixa.edtRecebidoChange(Sender: TObject);
var
  Troco: Int64;
begin
  if Trim(edtRecebido.Text) = '' then
    lblTroco.Caption := 'Troco: —'
  else if not CalcularTroco(Troco) then
    lblTroco.Caption := 'Informe um valor como 50,00.'
  else if Troco < 0 then
    lblTroco.Caption := 'Falta: ' + Dinheiro(-Troco / 100)
  else
    lblTroco.Caption := 'Troco: ' + Dinheiro(Troco / 100);
end;

procedure TFrmFrenteCaixa.btnFinalizarClick(Sender: TObject);
var
  Troco: Int64;
  TotalAnterior: Double;
  Arquivo: string;
  i: Integer; itens: array of Integer; qtds: array of Double;
begin
  if grd.RowCount < 2 then
  begin
    ShowMessage('Nenhum item na venda.');
    Exit;
  end;
  TotalAnterior := gTotal;
  if not AplicarCupom then Exit;
  if Round(TotalAnterior * 100) <> Round(gTotal * 100) then
  begin
    ShowMessage('Total atualizado para ' + Dinheiro(gTotal) + '. Confira e finalize novamente.');
    Exit;
  end;
  if cboForma.Text = 'Dinheiro' then
  begin
    if not CalcularTroco(Troco) then
    begin
      ShowMessage('Informe o valor recebido em dinheiro, por exemplo 50,00.');
      edtRecebido.SetFocus;
      Exit;
    end;
    if Troco < 0 then
    begin
      ShowMessage('Valor recebido menor que o total da venda. Falta ' + Dinheiro(-Troco / 100) + '.');
      edtRecebido.SetFocus;
      Exit;
    end;
  end;
  SetLength(itens, grd.RowCount - 1);
  SetLength(qtds, grd.RowCount - 1);
  for i := 1 to grd.RowCount - 1 do
  begin
    itens[i - 1] := StrToInt(grd.Cells[0, i]);
    qtds[i - 1] := StrToFloat(grd.Cells[2, i]);
  end;
  // cliente 6 = consumidor final (fixo)
  GravarPedido(6, itens, qtds, gTotal + gDesconto, gDesconto, 0, 0, gTotal);
  Executar('update pedidos set forma_id=' + IntToStr(IdDoCombo(cboForma)) + ', vendedor_id=' +
    IntToStr(IdDoCombo(cboVendedor)) + ' where id=' + IntToStr(gPedidoAtual));
  btnLimparClick(nil);
  lblDesc.Caption := 'Venda ' + IntToStr(gPedidoAtual) + ' registrada';
  if MessageDlg('Recibo de venda', lblDesc.Caption + '.' + LineEnding +
    'Gerar recibo não fiscal em texto na pasta de dados?',
    mtConfirmation, [mbOK, mbCancel], 0) <> mrOK then Exit;
  try
    Arquivo := GerarReciboCaixa(gPedidoAtual);
  except
    on E: Exception do
    begin
      ShowMessage('Venda registrada. Não foi possível gerar o recibo.' + LineEnding + E.Message);
      Exit;
    end;
  end;
  ShowMessage('Recibo salvo em ' + Arquivo);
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
      else if (ActiveControl = edtCupom) or (ActiveControl = btnAplicar) then
        Botao := btnAplicar
      else if ActiveControl = edtRecebido then
        Botao := btnFinalizar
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
