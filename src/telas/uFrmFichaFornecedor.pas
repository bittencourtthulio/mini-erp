unit uFrmFichaFornecedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmFichaFornecedor = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblTotal: TLabel;
    grd: TStringGrid;
    pnlRodape: TPanel;
    lblAviso: TLabel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    FId: Integer;
  end;

var
  FrmFichaFornecedor: TFrmFichaFornecedor;

implementation

uses
  uConexao, uFormatacao, uCompra;

{$R *.lfm}

procedure TFrmFichaFornecedor.FormShow(Sender: TObject);
var
  q: TSQLQuery;
  Total: Currency;
begin
  q := Consultar('select f.nome, coalesce(sum(round(c.qtd*c.custo, 2)), 0) as total ' +
    'from fornecedores f left join compras c on c.fornecedor_id=f.id ' +
    'where f.id=' + IntToStr(FId) + ' group by f.id, f.nome');
  try
    lblResumo.Caption := IntToStr(FId) + ' - ' + q.FieldByName('nome').AsString;
    Total := q.FieldByName('total').AsFloat;
  finally
    q.Free;
  end;
  lblTotal.Caption := 'Total comprado: ' + Dinheiro(Total);

  grd.FixedRows := 0;
  PreencherGrade(grd, SQLComprasFornecedor(FId));
  if grd.RowCount = 1 then
    lblAviso.Caption := 'Nenhuma compra para este fornecedor.'
  else
  begin
    lblAviso.Caption := 'Compras do fornecedor';
    grd.Row := 1;
  end;
  ActiveControl := grd;
end;

procedure TFrmFichaFornecedor.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFichaFornecedor.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmFichaFornecedor.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmFichaFornecedor.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
