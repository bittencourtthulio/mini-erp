unit uFrmProdutoCad;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, Dialogs, StdCtrls, ExtCtrls, Grids, Graphics, Types, LCLType;

type
  TFrmProdutoCad = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lbl_nome: TLabel;
    edt_nome: TEdit;
    lbl_preco: TLabel;
    edt_preco: TEdit;
    lbl_estoque: TLabel;
    edt_estoque: TEdit;
    lbl_minimo: TLabel;
    edt_minimo: TEdit;
    lbl_custo: TLabel;
    edt_custo: TEdit;
    lbl_codigo: TLabel;
    edt_codigo: TEdit;
    lbl_categoria_id: TLabel;
    cbo_categoria_id: TComboBox;
    lbl_marca_id: TLabel;
    cbo_marca_id: TComboBox;
    pnlRodape: TPanel;
    btnSalvar: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    procedure LimparCampos;
    procedure CarregarProduto;
  public
    FId: Integer;
  end;

var
  FrmProdutoCad: TFrmProdutoCad;

implementation

uses
  uConexao, uCombos, uProduto;

{$R *.lfm}

procedure TFrmProdutoCad.LimparCampos;
begin
  edt_nome.Text := '';
  edt_preco.Text := '0';
  edt_estoque.Text := '0';
  edt_minimo.Text := '0';
  edt_custo.Text := '0';
  edt_codigo.Text := '';
  cbo_categoria_id.ItemIndex := -1;
  cbo_marca_id.ItemIndex := -1;
end;

procedure TFrmProdutoCad.CarregarProduto;
var q: TSQLQuery;
begin
  q := Consultar('select * from produtos where id=' + IntToStr(FId));
  try
    if q.EOF then Exit;
    edt_nome.Text := q.FieldByName('nome').AsString;
    edt_preco.Text := q.FieldByName('preco').AsString;
    edt_estoque.Text := q.FieldByName('estoque').AsString;
    edt_minimo.Text := q.FieldByName('minimo').AsString;
    edt_custo.Text := q.FieldByName('custo').AsString;
    edt_codigo.Text := q.FieldByName('codigo').AsString;
    SelecionarCombo(cbo_categoria_id, q.FieldByName('categoria_id').AsInteger);
    SelecionarCombo(cbo_marca_id, q.FieldByName('marca_id').AsInteger);
  finally
    q.Free;
  end;
end;

procedure TFrmProdutoCad.FormShow(Sender: TObject);
begin
  CarregarCombo(cbo_categoria_id, 'select id, nome from categorias order by nome');
  CarregarCombo(cbo_marca_id, 'select id, nome from marcas order by nome');
  LimparCampos;
  if FId > 0 then
    CarregarProduto;
  if edt_nome.CanFocus then
    edt_nome.SetFocus;
end;

procedure TFrmProdutoCad.btnSalvarClick(Sender: TObject);
begin
  if not SalvarProduto(FId, edt_nome.Text,
      edt_preco.Text,
      edt_estoque.Text,
      edt_minimo.Text,
      edt_custo.Text,
      edt_codigo.Text,
      IntToStr(IdDoCombo(cbo_categoria_id)),
      IntToStr(IdDoCombo(cbo_marca_id))) then
  begin
    ShowMessage('Preencha o primeiro campo.');
    Exit;
  end;
  Close;
end;

procedure TFrmProdutoCad.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmProdutoCad.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

end.
