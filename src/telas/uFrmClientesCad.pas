unit uFrmClientesCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmClientesCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    l1: TLabel;
    edtNome: TEdit;
    l2: TLabel;
    edtDoc: TEdit;
    l3: TLabel;
    edtUF: TEdit;
    l4: TLabel;
    edtTipo: TEdit;
    l5: TLabel;
    edtLimite: TEdit;
    pnlRodape: TPanel;
    btnSalvar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    FId: Integer;
  end;

var
  FrmClientesCad: TFrmClientesCad;

implementation

uses
  uConexao, uCliente;

{$R *.lfm}

procedure TFrmClientesCad.FormShow(Sender: TObject);
var q: TSQLQuery;
begin
  edtNome.Text := ''; edtDoc.Text := ''; edtUF.Text := '';
  edtTipo.Text := 'C'; edtLimite.Text := '1000';
  if FId > 0 then
  begin
    q := Consultar('select * from clientes where id=' + IntToStr(FId));
    edtNome.Text := q.FieldByName('nome').AsString;
    edtDoc.Text := q.FieldByName('documento').AsString;
    edtUF.Text := q.FieldByName('uf').AsString;
    edtTipo.Text := q.FieldByName('tipo').AsString;
    edtLimite.Text := q.FieldByName('limite').AsString;
    q.Free;
  end;
  if edtNome.CanFocus then edtNome.SetFocus;
end;

procedure TFrmClientesCad.btnSalvarClick(Sender: TObject);
var limite: Double;
begin
  if Trim(edtNome.Text) = '' then
  begin
    ShowMessage('Informe o nome do cliente.');
    Exit;
  end;
  limite := StrToFloatDef(Trim(edtLimite.Text), -1);
  if limite < 0 then
  begin
    ShowMessage('Limite invalido: informe um valor igual ou maior que zero.');
    Exit;
  end;
  if not SalvarCliente(FId, Trim(edtNome.Text), edtDoc.Text, edtUF.Text, edtTipo.Text, limite) then
  begin
    ShowMessage('Nao foi possivel salvar o cliente.');
    Exit;
  end;
  ShowMessage('Cliente salvo com sucesso!');
  Close;
end;

procedure TFrmClientesCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmClientesCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
