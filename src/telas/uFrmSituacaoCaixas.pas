unit uFrmSituacaoCaixas;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmSituacaoCaixas = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grdCaixas: TStringGrid;
    pnlRodape: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmSituacaoCaixas: TFrmSituacaoCaixas;

implementation

uses
  uConexao;

{$R *.lfm}

procedure TFrmSituacaoCaixas.FormShow(Sender: TObject);
var
  Linha, Abertos: Integer;
begin
  grdCaixas.FixedRows := 0;
  PreencherGrade(grdCaixas,
    'select l.nome as "Loja", c.nome as "Caixa", c.situacao as "Situação" ' +
    'from caixas c left join lojas l on l.id=c.loja_id ' +
    'order by l.nome, c.loja_id, c.nome, c.id');

  Abertos := 0;
  for Linha := 1 to grdCaixas.RowCount - 1 do
    if SameText(Trim(grdCaixas.Cells[2, Linha]), 'Aberto') then
      Inc(Abertos);
  lblResumo.Caption := 'Caixas abertos: ' + IntToStr(Abertos);
  if grdCaixas.RowCount > 1 then
    grdCaixas.Row := 1
  else
    lblResumo.Caption := lblResumo.Caption + '  |  Nenhum caixa cadastrado';
  ActiveControl := grdCaixas;
end;

procedure TFrmSituacaoCaixas.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmSituacaoCaixas.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmSituacaoCaixas.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmSituacaoCaixas.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
