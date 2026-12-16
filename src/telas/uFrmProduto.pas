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
    lblTotal: TLabel;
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
  if edtBusca.CanFocus then edtBusca.SetFocus;
end;

procedure TFrmProduto.btnBuscarClick(Sender: TObject);
var
  Total: Integer;
begin
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLProduto(edtBusca.Text));
  Total := grd.RowCount - 1;
  if Total = 1 then
    lblTotal.Caption := '1 produto'
  else
    lblTotal.Caption := IntToStr(Total) + ' produtos';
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
  if Sender = btnNovo then
    btnNovo.Color := $00eae7e1
  else
    TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmProduto.BotaoExit(Sender: TObject);
begin
  if Sender = btnNovo then
    btnNovo.Color := $001ca6ea
  else
    TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmProduto.btnExcluirClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := IdSelecionado;
  if Id = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if ProdutoTemMovimento(Id) then
  begin
    ShowMessage('Este produto consta em itens de pedido ou em compras e não pode ser excluído.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este produto?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirProduto(Id);
  btnBuscarClick(nil);
end;

procedure TFrmProduto.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmProduto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
  begin
    Key := 0;
    Close;
  end
  else if Key = VK_RETURN then
  begin
    Key := 0;
    if ActiveControl = edtBusca then
      btnBuscarClick(edtBusca)
    else if ActiveControl = grd then
      btnFichaClick(grd)
    else if (ActiveControl is TPanel) and Assigned(TPanel(ActiveControl).OnClick) then
      TPanel(ActiveControl).OnClick(ActiveControl);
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
