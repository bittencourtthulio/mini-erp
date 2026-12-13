unit uFrmProduto;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmProduto = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    edtBusca: TEdit;
    btnBuscar: TPanel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    btnNovo: TPanel;
    btnEditar: TPanel;
    btnFicha: TPanel;
    btnExcluir: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnFichaClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    function IdSelecionado: Integer;
    procedure AbrirCadastro(Id: Integer);
  end;

var
  FrmProduto: TFrmProduto;

implementation

uses
  uConexao, uProduto, uFrmProdutoCad, uFrmFichaProduto;

{$R *.lfm}

procedure TFrmProduto.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmProduto.btnBuscarClick(Sender: TObject);
begin
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLProduto(edtBusca.Text));
end;

procedure TFrmProduto.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmProduto.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmProduto.btnFichaClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := IdSelecionado;
  if Id = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  FrmFichaProduto.FId := Id;
  FrmFichaProduto.PopupMode := pmExplicit;
  FrmFichaProduto.PopupParent := Self;
  FrmFichaProduto.ShowModal;
end;

procedure TFrmProduto.BotaoEnter(Sender: TObject);
begin
  btnFicha.Color := $001ca6ea;
end;

procedure TFrmProduto.BotaoExit(Sender: TObject);
begin
  btnFicha.Color := $00eae7e1;
end;

procedure TFrmProduto.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirProduto(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmProduto.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmProduto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close
  else if (Key = VK_RETURN) and ((ActiveControl = grd) or (ActiveControl = btnFicha)) then
  begin
    Key := 0;
    btnFichaClick(nil);
  end;
end;

function TFrmProduto.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmProduto.AbrirCadastro(Id: Integer);
begin
  FrmProdutoCad.FId := Id;
  FrmProdutoCad.PopupMode := pmExplicit;
  FrmProdutoCad.PopupParent := Self;
  FrmProdutoCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
