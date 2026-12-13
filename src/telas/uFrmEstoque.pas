unit uFrmEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmEstoque = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    chkAbaixoMinimo: TCheckBox;
    grd: TStringGrid;
    l1: TLabel;
    edtQtd: TEdit;
    pnlRodape: TPanel;
    btnEntrada: TPanel;
    btnInventario: TPanel;
    btnMov: TPanel;
    btnPosicao: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure MostrarPosicao(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure btnEntradaClick(Sender: TObject);
    procedure btnInventarioClick(Sender: TObject);
    procedure btnMovClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    FMovimentos: Boolean;
    function ProdutoSelecionado: Integer;
  end;

var
  FrmEstoque: TFrmEstoque;

implementation

uses
  uConexao, uEstoque, uMovimento, uInventario;

{$R *.lfm}

procedure TFrmEstoque.FormShow(Sender: TObject);
begin
  MostrarPosicao(nil);
  ActiveControl := chkAbaixoMinimo;
end;

procedure TFrmEstoque.MostrarPosicao(Sender: TObject);
begin
  FMovimentos := False;
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLPosicao(chkAbaixoMinimo.Checked));
  if grd.RowCount > 1 then
  begin
    grd.Row := 1;
    lblResumo.Caption := 'Selecione um produto para dar entrada ou ajustar';
  end
  else
    lblResumo.Caption := 'Nenhum produto encontrado.';
end;

function TFrmEstoque.ProdutoSelecionado: Integer;
begin
  Result := 0;
  if not FMovimentos and (grd.Row > 0) and (grd.Row < grd.RowCount) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmEstoque.btnEntradaClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := ProdutoSelecionado;
  if Id = 0 then
    Exit;
  EntradaEstoque(Id, StrToFloatDef(edtQtd.Text, 0));
  edtQtd.Clear;
  MostrarPosicao(nil);
end;

procedure TFrmEstoque.btnInventarioClick(Sender: TObject);
var
  Id: Integer;
  Qtd: Double;
begin
  Id := ProdutoSelecionado;
  if (Id = 0) or not TryStrToFloat(edtQtd.Text, Qtd) then
    Exit;
  AjustarInventario(Id, Qtd);
  edtQtd.Clear;
  MostrarPosicao(nil);
end;

procedure TFrmEstoque.btnMovClick(Sender: TObject);
begin
  FMovimentos := True;
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLMovimentos);
  lblResumo.Caption := 'Movimentos de estoque';
end;

procedure TFrmEstoque.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Font.Style := [fsBold, fsUnderline];
end;

procedure TFrmEstoque.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Font.Style := [fsBold];
end;

procedure TFrmEstoque.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmEstoque.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    Close;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if ActiveControl = chkAbaixoMinimo then
      MostrarPosicao(nil)
    else if (ActiveControl = grd) and (ProdutoSelecionado > 0) then
      edtQtd.SetFocus
    else if (ActiveControl = edtQtd) or (ActiveControl = btnEntrada) then
      btnEntradaClick(Sender)
    else if ActiveControl = btnInventario then
      btnInventarioClick(Sender)
    else if ActiveControl = btnMov then
      btnMovClick(Sender)
    else if ActiveControl = btnPosicao then
      MostrarPosicao(nil)
    else if ActiveControl = btnVoltar then
      Close;
  end;
end;

end.
