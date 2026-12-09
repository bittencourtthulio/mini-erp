unit uFrmRelatorios;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Forms, Controls, Dialogs, ExtCtrls, Graphics, LCLType, uRelCatalogo;

type
  TFrmRelatorios = class(TForm)
    pbCatalogo: TPaintBox;
    sbxFolha: TScrollBox;
    pbFolha: TPaintBox;
    pnlRodape: TPanel;
    btnCSV: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure pbCatalogoPaint(Sender: TObject);
    procedure pbCatalogoMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure pbFolhaPaint(Sender: TObject);
    procedure btnCSVClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
  private
    FDados: TDadosRelatorio;
    FAtual: Integer;
    function TopoDoItem(Indice: Integer): Integer;
    procedure DesenharTituloGrupo(Indice, Y: Integer);
    procedure DesenharItem(Indice, Y: Integer);
  public
    procedure Abrir(Indice: Integer);
    property Dados: TDadosRelatorio read FDados;
  end;

var
  FrmRelatorios: TFrmRelatorios;

implementation

uses
  uExportaCSV, uCliente, uRelDesenho;

{$R *.lfm}

const
  ALT_ITEM = 28;

// posicao vertical do item no catalogo, contando os titulos de grupo
function TFrmRelatorios.TopoDoItem(Indice: Integer): Integer;
var
  i: Integer;
begin
  Result := 4;
  for i := 0 to Indice do
  begin
    if (i = 0) or (GrupoRelatorio(i) <> GrupoRelatorio(i - 1)) then
      Inc(Result, 30);
    if i < Indice then
      Inc(Result, ALT_ITEM);
  end;
end;

// titulo do grupo, quando o item abre um grupo novo
procedure TFrmRelatorios.DesenharTituloGrupo(Indice, Y: Integer);
begin
  if (Indice > 0) and (GrupoRelatorio(Indice) = GrupoRelatorio(Indice - 1)) then
    Exit;
  with pbCatalogo.Canvas do
  begin
    Font.Height := -12;
    Font.Style := [];
    Font.Color := $007D7566;
    TextOut(14, Y - 22, GrupoRelatorio(Indice));
  end;
end;

procedure TFrmRelatorios.DesenharItem(Indice, Y: Integer);
begin
  with pbCatalogo.Canvas do
  begin
    if Indice = FAtual then
    begin
      Brush.Style := bsSolid;
      Brush.Color := clWhite;
      FillRect(0, Y, pbCatalogo.Width, Y + ALT_ITEM);
      Brush.Color := $001CA6EA;
      FillRect(0, Y, 4, Y + ALT_ITEM);
      Brush.Style := bsClear;
      Font.Style := [fsBold];
    end
    else
      Font.Style := [];
    Font.Height := -14;
    Font.Color := $002C261B;
    TextOut(14, Y + 6, NomeRelatorio(Indice));
  end;
end;

procedure TFrmRelatorios.pbCatalogoPaint(Sender: TObject);
var
  i, Y: Integer;
begin
  for i := 0 to QuantidadeRelatorios - 1 do
  begin
    Y := TopoDoItem(i);
    pbCatalogo.Canvas.Brush.Style := bsClear;
    DesenharTituloGrupo(i, Y);
    DesenharItem(i, Y);
  end;
end;

procedure TFrmRelatorios.pbCatalogoMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
begin
  for i := 0 to QuantidadeRelatorios - 1 do
    if (Y >= TopoDoItem(i)) and (Y < TopoDoItem(i) + ALT_ITEM) then
      Abrir(i);
end;

procedure TFrmRelatorios.Abrir(Indice: Integer);
begin
  FAtual := Indice;
  MontarRelatorio(Indice, FDados);
  sbxFolha.VertScrollBar.Position := 0;
  pbFolha.SetBounds(0, 0, sbxFolha.Width - 18, AlturaFolha(FDados));
  pbCatalogo.Invalidate;
  pbFolha.Invalidate;
end;

procedure TFrmRelatorios.pbFolhaPaint(Sender: TObject);
begin
  DesenharFolha(pbFolha.Canvas, pbFolha.Width, FDados);
end;

procedure TFrmRelatorios.FormShow(Sender: TObject);
begin
  Abrir(0);
end;

procedure TFrmRelatorios.btnCSVClick(Sender: TObject);
begin
  // a conferencia nao tem consulta propria
  if FAtual = 0 then
    ExportarCSV(SQLClientes(''), 'clientes.csv')
  else
    ExportarCSV(SQLRelatorio(FAtual), 'relatorio.csv');
  ShowMessage('Arquivo gerado na pasta dados.');
end;

procedure TFrmRelatorios.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmRelatorios.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
