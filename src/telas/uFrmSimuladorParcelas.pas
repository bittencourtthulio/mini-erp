unit uFrmSimuladorParcelas;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmSimuladorParcelas = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblValor: TLabel;
    lblCondicao: TLabel;
    cboCondicao: TComboBox;
    edtValor: TEdit;
    btnSimular: TPanel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    lblAviso: TLabel;
    btnVoltar: TPanel;
    procedure EntradaAlterada(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnSimularClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmSimuladorParcelas: TFrmSimuladorParcelas;

implementation

uses
  uConexao, uCombos, uFormatacao, uCondicaoPagamento;

{$R *.lfm}

function LerCentavos(const Texto: string; out Total: Int64): Boolean;
var
  S: string;
  I, Separador: Integer;
begin
  Result := False;
  Total := 0;
  S := Trim(Texto);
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
  Result := (Total > 0) and (Total < 1000000000000000);
end;

procedure TFrmSimuladorParcelas.FormShow(Sender: TObject);
begin
  grd.Cells[0, 0] := 'Parcela';
  grd.Cells[1, 0] := 'Vencimento';
  grd.Cells[2, 0] := 'Valor';
  CarregarCombo(cboCondicao, SQLCondicaoPagamento(''));
  edtValor.Clear;
  EntradaAlterada(nil);
  ActiveControl := edtValor;
end;

procedure TFrmSimuladorParcelas.EntradaAlterada(Sender: TObject);
begin
  grd.RowCount := 2;
  grd.Cells[0, 1] := '';
  grd.Cells[1, 1] := '';
  grd.Cells[2, 1] := '';
  lblAviso.Caption := '';
  if cboCondicao.Items.Count = 0 then
    lblAviso.Caption := 'Nenhuma condição de pagamento cadastrada.';
end;

procedure TFrmSimuladorParcelas.btnSimularClick(Sender: TObject);
var
  Q: TSQLQuery;
  Total, Base, Parcela: Int64;
  I, Quantidade, Dias: Integer;
  Hoje: TDateTime;
begin
  EntradaAlterada(nil);
  if not LerCentavos(edtValor.Text, Total) then
  begin
    lblAviso.Caption := 'Informe um valor positivo com até duas casas decimais. Exemplo: 1250,50.';
    ActiveControl := edtValor;
    edtValor.SelectAll;
    Exit;
  end;
  if cboCondicao.ItemIndex < 0 then
  begin
    lblAviso.Caption := 'Selecione uma condição de pagamento cadastrada.';
    ActiveControl := cboCondicao;
    Exit;
  end;

  Hoje := Date;
  Q := Consultar('select parcelas, dias from condicoes where id=' +
    IntToStr(IdDoCombo(cboCondicao)) +
    ' and parcelas between 1 and 10000 and parcelas=cast(parcelas as integer)' +
    ' and dias>=0 and dias=cast(dias as integer) and dias*parcelas<=' +
    IntToStr(Trunc(EncodeDate(9999, 12, 31) - Hoje)));
  try
    if Q.EOF then
    begin
      lblAviso.Caption := 'Confira a condição de pagamento. Use de 1 a 10000 parcelas e um intervalo válido em dias.';
      ActiveControl := cboCondicao;
      Exit;
    end;
    Quantidade := Q.Fields[0].AsInteger;
    Dias := Q.Fields[1].AsInteger;
  finally
    Q.Free;
  end;

  Base := Total div Quantidade;
  grd.BeginUpdate;
  try
    grd.RowCount := Quantidade + 1;
    for I := 1 to Quantidade do
    begin
      Parcela := Base;
      if I = Quantidade then
        Parcela := Parcela + Total mod Quantidade;
      grd.Cells[0, I] := IntToStr(I);
      grd.Cells[1, I] := FormatDateTime('dd"/"mm"/"yyyy', Hoje + I * Dias);
      grd.Cells[2, I] := Dinheiro(Parcela / 100.0);
    end;
    grd.Row := 1;
  finally
    grd.EndUpdate;
  end;
end;

procedure TFrmSimuladorParcelas.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmSimuladorParcelas.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmSimuladorParcelas.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmSimuladorParcelas.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        Close;
      end;
    VK_RETURN:
      begin
        Key := 0;
        if ActiveControl = btnVoltar then
          Close
        else
          btnSimularClick(nil);
      end;
  end;
end;

end.
