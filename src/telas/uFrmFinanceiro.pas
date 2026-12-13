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
    btnSimulador: TPanel;
    btnAgenda: TPanel;
    btnFechamento: TPanel;
    procedure btnSimuladorClick(Sender: TObject);
    procedure btnFechamentoClick(Sender: TObject);
    procedure btnAgendaClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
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
  uConexao, uContasReceber, uContasPagar, uCaixa, uJuros, uBoleto, uFormatacao, uFrmContaPagar, uFrmAgendaVencimentos, uFrmFechamentoCaixa, uFrmSimuladorParcelas;

{$R *.lfm}

procedure TFrmFinanceiro.FormShow(Sender: TObject);
begin
  PreencherGrade(grdReceber, SQLReceber);
  PreencherGrade(grdPagar, SQLPagar);
  mem.Lines.Text := 'Saldo previsto: ' + Dinheiro(SaldoPrevisto);
end;

procedure TFrmFinanceiro.btnReceberClick(Sender: TObject);
var id: Integer; v: Double; venc: string;
begin
  if grdReceber.Row < 1 then Exit;
  id := StrToInt(grdReceber.Cells[0, grdReceber.Row]);
  venc := grdReceber.Cells[2, grdReceber.Row];
  v := StrToFloatDef(grdReceber.Cells[3, grdReceber.Row], 0);
  v := ValorComJuros(v, EncodeDate(StrToInt(Copy(venc, 1, 4)), StrToInt(Copy(venc, 6, 2)), StrToInt(Copy(venc, 9, 2))), Date);
  BaixarTitulo(id);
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

procedure TFrmFinanceiro.btnFechamentoClick(Sender: TObject);
begin
  FrmFechamentoCaixa.ShowModal;
end;

procedure TFrmFinanceiro.btnSimuladorClick(Sender: TObject);
begin
  FrmSimuladorParcelas.ShowModal;
end;

procedure TFrmFinanceiro.btnAgendaClick(Sender: TObject);
begin
  FrmAgendaVencimentos.ShowModal;
end;

procedure TFrmFinanceiro.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmFinanceiro.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmFinanceiro.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFinanceiro.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ActiveControl = btnSimulador) then
  begin
    Key := 0;
    btnSimuladorClick(Sender);
  end
  else if (Key = VK_RETURN) and (ActiveControl = btnAgenda) then
  begin
    Key := 0;
    btnAgendaClick(Sender);
  end
  else if (Key = VK_RETURN) and (ActiveControl = btnFechamento) then
  begin
    Key := 0;
    btnFechamentoClick(Sender);
  end
  else if Key = VK_ESCAPE then
    Close;
end;

end.
