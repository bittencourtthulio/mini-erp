unit uFrmFechamentoCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmFechamentoCaixa = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grdVendas: TStringGrid;
    lblContado: TLabel;
    edtContado: TEdit;
    lblDinheiro: TLabel;
    lblDiferenca: TLabel;
    pnlRodape: TPanel;
    btnConferir: TPanel;
    btnVoltar: TPanel;
    procedure edtContadoChange(Sender: TObject);
    procedure btnConferirClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FVendasDinheiro: Currency;
  end;

var
  FrmFechamentoCaixa: TFrmFechamentoCaixa;

implementation

uses
  uConexao, uFormatacao;

{$R *.lfm}

procedure TFrmFechamentoCaixa.FormShow(Sender: TObject);
var
  Hoje: TDateTime;
  q: TSQLQuery;
  Linha: Integer;
  Total: Currency;
begin
  Hoje := Date;
  lblResumo.Caption := 'Pedidos fechados em ' + FormatDateTime('dd/mm/yyyy', Hoje);
  FVendasDinheiro := 0;
  grdVendas.FixedRows := 0;
  grdVendas.RowCount := 1;
  grdVendas.Cells[0, 0] := 'Forma de pagamento';
  grdVendas.Cells[1, 0] := 'Total vendido';
  q := Consultar('select f.nome, round(coalesce(sum(p.total), 0), 2) as total ' +
    'from formas_pagamento f left join pedidos p on p.forma_id=f.id ' +
    'and p.status=''FECHADO'' and p.data=' + QuotedStr(DataSQL(Hoje)) +
    ' group by f.id, f.nome order by f.nome');
  try
    while not q.EOF do
    begin
      Linha := grdVendas.RowCount;
      grdVendas.RowCount := Linha + 1;
      Total := q.FieldByName('total').AsCurrency;
      grdVendas.Cells[0, Linha] := q.FieldByName('nome').AsString;
      grdVendas.Cells[1, Linha] := Dinheiro(Total);
      if SameText(Trim(grdVendas.Cells[0, Linha]), 'Dinheiro') then
        FVendasDinheiro := FVendasDinheiro + Total;
      q.Next;
    end;
  finally
    q.Free;
  end;
  if grdVendas.RowCount > 1 then
  begin
    grdVendas.FixedRows := 1;
    grdVendas.Row := 1;
  end;
  AjustarColunas(grdVendas);
  lblDinheiro.Caption := 'Vendas em Dinheiro: ' + Dinheiro(FVendasDinheiro);
  edtContado.Clear;
  lblDiferenca.Caption := '';
  ActiveControl := edtContado;
end;

procedure TFrmFechamentoCaixa.edtContadoChange(Sender: TObject);
begin
  lblDiferenca.Caption := '';
end;

function LerContado(const Texto: string; out Valor: Currency): Boolean;
var
  S: string;
  I, Separador: Integer;
begin
  Result := False;
  S := Trim(Texto);
  if S = '' then Exit;
  Separador := 0;
  for I := 1 to Length(S) do
    if S[I] in [',', '.'] then
    begin
      if (Separador <> 0) or (I = 1) or (I = Length(S)) or (Length(S) - I > 2) then Exit;
      Separador := I;
      S[I] := DefaultFormatSettings.DecimalSeparator;
    end
    else if not (S[I] in ['0'..'9']) then Exit;
  Result := TryStrToCurr(S, Valor);
end;

procedure TFrmFechamentoCaixa.btnConferirClick(Sender: TObject);
var
  Contado, Diferenca: Currency;
begin
  if not LerContado(edtContado.Text, Contado) then
  begin
    lblDiferenca.Caption := 'Informe um valor como 150,00, sem separador de milhar.';
    edtContado.SetFocus;
    edtContado.SelectAll;
    Exit;
  end;
  Diferenca := Contado - FVendasDinheiro;
  if Diferenca > 0 then
    lblDiferenca.Caption := 'Sobra de ' + Dinheiro(Diferenca)
  else if Diferenca < 0 then
    lblDiferenca.Caption := 'Falta de ' + Dinheiro(-Diferenca)
  else
    lblDiferenca.Caption := 'Caixa confere. Diferença: ' + Dinheiro(0);
end;

procedure TFrmFechamentoCaixa.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFechamentoCaixa.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmFechamentoCaixa.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmFechamentoCaixa.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
          btnConferirClick(Sender);
      end;
  end;
end;

end.
