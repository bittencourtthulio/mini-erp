unit uFrmClientes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmClientes = class(TForm)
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
  FrmClientes: TFrmClientes;

implementation

uses
  uConexao, uCliente, uFrmClientesCad, uFrmFichaCliente;

{$R *.lfm}

procedure TFrmClientes.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
end;

procedure TFrmClientes.btnBuscarClick(Sender: TObject);
begin
  PreencherGrade(grd, SQLClientes(edtBusca.Text));
end;

procedure TFrmClientes.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(0);
end;

procedure TFrmClientes.btnEditarClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
    ShowMessage('Selecione um registro na lista.')
  else
    AbrirCadastro(IdSelecionado);
end;

procedure TFrmClientes.btnFichaClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := IdSelecionado;
  if Id = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  FrmFichaCliente.FId := Id;
  FrmFichaCliente.PopupMode := pmExplicit;
  FrmFichaCliente.PopupParent := Self;
  FrmFichaCliente.ShowModal;
end;

procedure TFrmClientes.BotaoEnter(Sender: TObject);
begin
  btnFicha.Color := $001ca6ea;
end;

procedure TFrmClientes.BotaoExit(Sender: TObject);
begin
  btnFicha.Color := $00eae7e1;
end;

procedure TFrmClientes.btnExcluirClick(Sender: TObject);
begin
  if IdSelecionado = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if MessageDlg('Excluir', 'Excluir este cliente?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ExcluirCliente(IdSelecionado);
  btnBuscarClick(nil);
end;

procedure TFrmClientes.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmClientes.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close
  else if (Key = VK_RETURN) and ((ActiveControl = grd) or (ActiveControl = btnFicha)) then
  begin
    Key := 0;
    btnFichaClick(nil);
  end;
end;

function TFrmClientes.IdSelecionado: Integer;
begin
  Result := 0;
  if (grd.RowCount > 1) and (grd.Row > 0) then
    Result := StrToIntDef(grd.Cells[0, grd.Row], 0);
end;

procedure TFrmClientes.AbrirCadastro(Id: Integer);
begin
  FrmClientesCad.FId := Id;
  FrmClientesCad.PopupMode := pmExplicit;
  FrmClientesCad.PopupParent := Self;
  FrmClientesCad.ShowModal;
  btnBuscarClick(nil);
end;

end.
