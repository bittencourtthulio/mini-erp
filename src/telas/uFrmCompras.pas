unit uFrmCompras;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmCompras = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    grd: TStringGrid;
    l1: TLabel;
    cboFornecedor: TComboBox;
    l2: TLabel;
    cboProduto: TComboBox;
    l3: TLabel;
    edtQtd: TEdit;
    l4: TLabel;
    edtCusto: TEdit;
    pnlRodape: TPanel;
    btnRegistrar: TPanel;
    btnSugestao: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnRegistrarClick(Sender: TObject);
    procedure btnSugestaoClick(Sender: TObject);
    procedure btnSugestaoEnter(Sender: TObject);
    procedure btnSugestaoExit(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmCompras: TFrmCompras;

implementation

uses
  uConexao, uCombos, uCompra, uFrmSugestaoCompra;

{$R *.lfm}

procedure TFrmCompras.FormShow(Sender: TObject);
begin
  CarregarCombo(cboFornecedor, 'select id, nome from fornecedores order by nome');
  CarregarCombo(cboProduto, 'select id, nome from produtos order by nome');
  edtQtd.Text := ''; edtCusto.Text := '';
  PreencherGrade(grd, SQLCompras);
end;

procedure TFrmCompras.btnRegistrarClick(Sender: TObject);
begin
  if not RegistrarCompra(IdDoCombo(cboFornecedor), IdDoCombo(cboProduto), StrToFloatDef(edtQtd.Text, 0),
    StrToFloatDef(edtCusto.Text, 0)) then
  begin
    ShowMessage('Informe quantidade e custo.');
    Exit;
  end;
  FormShow(nil);
end;

procedure TFrmCompras.btnSugestaoClick(Sender: TObject);
begin
  FrmSugestaoCompra.ShowModal;
end;

procedure TFrmCompras.btnSugestaoEnter(Sender: TObject);
begin
  btnSugestao.Color := $001ca6ea;
end;

procedure TFrmCompras.btnSugestaoExit(Sender: TObject);
begin
  btnSugestao.Color := $00eae7e1;
end;

procedure TFrmCompras.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmCompras.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ActiveControl = btnSugestao) then
  begin
    Key := 0;
    btnSugestaoClick(Sender);
  end
  else if Key = VK_ESCAPE then
    Close;
end;

end.
