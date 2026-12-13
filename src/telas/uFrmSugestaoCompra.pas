unit uFrmSugestaoCompra;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmSugestaoCompra = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmSugestaoCompra: TFrmSugestaoCompra;

implementation

uses
  uConexao, uReposicao;

{$R *.lfm}

procedure TFrmSugestaoCompra.FormShow(Sender: TObject);
begin
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLSugestaoCompra);
  if grd.RowCount > 1 then
  begin
    grd.Row := 1;
    lblResumo.Caption := 'Produtos abaixo do mínimo por fornecedor da última compra. Comprar = 2 × mínimo - saldo.';
  end
  else
    lblResumo.Caption := 'Nenhum produto abaixo do mínimo.';
  ActiveControl := grd;
end;

procedure TFrmSugestaoCompra.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmSugestaoCompra.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmSugestaoCompra.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmSugestaoCompra.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
