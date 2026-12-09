unit uFrmFinanceiro;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFinanceiro = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    grdReceber: TStringGrid;
    l2: TLabel;
    grdPagar: TStringGrid;
    mem: TMemo;
    pnlRodape: TPanel;
    btnReceber: TPanel;
    btnPagar: TPanel;
    btnLancar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnReceberClick(Sender: TObject);
    procedure btnPagarClick(Sender: TObject);
    procedure btnLancarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmFinanceiro: TFrmFinanceiro;

implementation

uses
  uConexao, uContasReceber, uContasPagar, uCaixa, uJuros, uBoleto, uFormatacao, uFrmContaPagar;

{$R *.lfm}

procedure TFrmFinanceiro.FormShow(Sender: TObject);
begin
  PreencherGrade(grdReceber, SQLReceber);
  PreencherGrade(grdPagar, SQLPagar);
  mem.Lines.Text := 'Saldo previsto: ' + Dinheiro(SaldoPrevisto);
end;

// data no formato aaaa-mm-dd da grade
function DataDaGrade(const S: string; out Data: TDateTime): Boolean;
begin
  Result := TryEncodeDate(StrToIntDef(Copy(S, 1, 4), 0), StrToIntDef(Copy(S, 6, 2), 0),
    StrToIntDef(Copy(S, 9, 2), 0), Data);
end;

procedure TFrmFinanceiro.btnReceberClick(Sender: TObject);
var id: Integer; v: Double; venc: TDateTime;
begin
  if grdReceber.Row < 1 then Exit;
  id := StrToIntDef(grdReceber.Cells[0, grdReceber.Row], 0);
  v := StrToFloatDef(grdReceber.Cells[3, grdReceber.Row], 0);
  if not DataDaGrade(grdReceber.Cells[2, grdReceber.Row], venc) or (id <= 0) or (v <= 0) then
  begin
    ShowMessage('Titulo invalido: confira vencimento e valor.');
    Exit;
  end;
  v := ValorComJuros(v, venc, Date);
  BaixarTitulo(id, v);
  FormShow(nil);
  mem.Lines.Add('Recebido ' + Dinheiro(v) + ' | boleto ' + LinhaBoleto(id, v));
end;

procedure TFrmFinanceiro.btnPagarClick(Sender: TObject);
begin
  if grdPagar.Row < 1 then Exit;
  PagarConta(StrToInt(grdPagar.Cells[0, grdPagar.Row]));
  FormShow(nil);
end;

procedure TFrmFinanceiro.btnLancarClick(Sender: TObject);
begin
  FrmContaPagar.ShowModal;
  FormShow(nil);
end;

procedure TFrmFinanceiro.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFinanceiro.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
