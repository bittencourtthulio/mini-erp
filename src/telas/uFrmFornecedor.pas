unit uFrmFornecedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmFornecedor = class(TForm)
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
  FrmFornecedor: TFrmFornecedor;

implementation

uses
  uConexao, uFornecedor, uFrmFornecedorCad, uFrmFichaFornecedor;

{$R *.lfm}

procedure TFrmFornecedor.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmFornecedor.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLFornecedor(edtBusca.Text));
end;

procedure TFrmFornecedor.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmFornecedor.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmFornecedor.btnFichaClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := IdSelecionado;
  if Id = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  FrmFichaFornecedor.FId := Id;
  FrmFichaFornecedor.PopupMode := pmExplicit;
  FrmFichaFornecedor.PopupParent := Self;
  FrmFichaFornecedor.ShowModal;
end;

procedure TFrmFornecedor.BotaoEnter(Sender: TObject);
begin
  btnFicha.Color := $001ca6ea;
end;

procedure TFrmFornecedor.BotaoExit(Sender: TObject);
begin
  btnFicha.Color := $00eae7e1;
end;

procedure TFrmFornecedor.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este fornecedor?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirFornecedor(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmFornecedor.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFornecedor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close
  else if (Key = VK_RETURN) and ((ActiveControl = grd) or (ActiveControl = btnFicha)) then
  begin
    Key := 0;
    btnFichaClick(nil);
  end;
end;

function TFrmFornecedor.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmFornecedor.AbrirCadastro(Id: Integer);
begin
  FrmFornecedorCad.FId := Id;
  FrmFornecedorCad.PopupMode := pmExplicit;
  FrmFornecedorCad.PopupParent := Self;
  FrmFornecedorCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
