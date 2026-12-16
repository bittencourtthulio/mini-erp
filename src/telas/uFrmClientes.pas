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
  FrmClientes: TFrmClientes;

implementation

uses
  uConexao, uCliente, uValidacao, uFrmClientesCad, uFrmFichaCliente;

{$R *.lfm}

procedure TFrmClientes.FormShow(Sender: TObject);
begin
  edtBusca.Text := '';
  btnBuscarClick(nil);
  if edtBusca.CanFocus then edtBusca.SetFocus;
end;

function SQLBuscaClientes(const Filtro: string): string;
var
  Termo, Digitos: string;
  C: Char;
begin
  Termo := Trim(Filtro);
  Result := 'select id as "Cod", nome as "Nome", documento as "CNPJ", ' +
    'uf as "UF", tipo as "Tipo", limite as "Limite" from clientes';
  if Termo <> '' then
  begin
    Result := Result + ' where instr(lower(nome), lower(' + QuotedStr(Termo) + ')) > 0';
    Digitos := SoDigitos(Termo);
    for C in Termo do
      if not (C in ['0'..'9', '.', '/', '-', ' ']) then
      begin
        Digitos := '';
        Break;
      end;
    if Digitos <> '' then
      Result := Result +
        ' or instr(replace(replace(replace(replace(documento, ''.'', ''''), ' +
        '''/'', ''''), ''-'', ''''), '' '', ''''), ' + QuotedStr(Digitos) + ') > 0';
  end;
  Result := Result + ' order by id';
end;

procedure TFrmClientes.btnBuscarClick(Sender: TObject);
var
  Total: Integer;
begin
  grd.FixedRows := 0;
  PreencherGrade(grd, SQLBuscaClientes(edtBusca.Text));
  Total := grd.RowCount - 1;
  if Total = 1 then
    lblTotal.Caption := '1 cliente'
  else
    lblTotal.Caption := IntToStr(Total) + ' clientes';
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
  if Sender = btnNovo then
    btnNovo.Color := $00eae7e1
  else
    TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmClientes.BotaoExit(Sender: TObject);
begin
  if Sender = btnNovo then
    btnNovo.Color := $001ca6ea
  else
    TPanel(Sender).Color := $00eae7e1;
end;

function PodeExcluirCliente(Id: Integer): Boolean;
begin
  Result := Valor('select exists(select 1 from pedidos where cliente_id=' + IntToStr(Id) + ')') = '0';
  if not Result then
    ShowMessage('Este cliente tem pedidos e não pode ser excluído.');
end;

procedure TFrmClientes.btnExcluirClick(Sender: TObject);
var
  Id: Integer;
begin
  Id := IdSelecionado;
  if Id = 0 then
  begin
    ShowMessage('Selecione um registro na lista.');
    Exit;
  end;
  if not PodeExcluirCliente(Id) then
    Exit;
  if MessageDlg('Excluir', 'Excluir este cliente?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  if not PodeExcluirCliente(Id) then
    Exit;
  ExcluirCliente(Id);
  btnBuscarClick(nil);
end;

procedure TFrmClientes.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmClientes.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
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
