unit uFrmConsultaPreco;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmConsultaPreco = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    edtBusca: TEdit;
    btnBuscar: TPanel;
    btnPromocoes: TPanel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    lblAviso: TLabel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure btnPromocoesClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmConsultaPreco: TFrmConsultaPreco;

implementation

uses
  uConexao, uProduto, uFrmPromocoesHoje;

{$R *.lfm}

procedure TFrmConsultaPreco.FormShow(Sender: TObject);
begin
  edtBusca.Clear;
  ActiveControl := edtBusca;
  btnBuscarClick(nil);
end;

procedure TFrmConsultaPreco.btnBuscarClick(Sender: TObject);
begin
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLConsultaPreco(edtBusca.Text));
  grd.Cells[0, 0] := 'Código';
  grd.Cells[3, 0] := 'Preço de venda';
  if grd.RowCount = 1 then
    lblAviso.Caption := 'Produto não encontrado.'
  else
  begin
    lblAviso.Caption := '';
    grd.Row := 1;
  end;
  ActiveControl := edtBusca;
  edtBusca.SelectAll;
end;

procedure TFrmConsultaPreco.btnPromocoesClick(Sender: TObject);
begin
  FrmPromocoesHoje.ShowModal;
end;

procedure TFrmConsultaPreco.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmConsultaPreco.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmConsultaPreco.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmConsultaPreco.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
        else if ActiveControl = btnPromocoes then
          btnPromocoesClick(nil)
        else
          btnBuscarClick(nil);
      end;
  end;
end;

end.
