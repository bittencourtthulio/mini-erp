unit uFrmFichaProduto;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmFichaProduto = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblSaldo: TLabel;
    lblMinimo: TLabel;
    lblCusto: TLabel;
    lblPreco: TLabel;
    lblTabelas: TLabel;
    grdPrecos: TStringGrid;
    lblCompras: TLabel;
    grdCompras: TStringGrid;
    pnlRodape: TPanel;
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
  FrmFichaProduto: TFrmFichaProduto;

implementation

uses
  uConexao, uFormatacao;

{$R *.lfm}

procedure TFrmFichaProduto.FormShow(Sender: TObject);
var
  q: TSQLQuery;
begin
  q := Consultar('select nome, estoque, minimo, custo, preco from produtos where id=' + IntToStr(FId));
  try
    lblResumo.Caption := IntToStr(FId) + ' - ' + q.FieldByName('nome').AsString;
    lblSaldo.Caption := 'Saldo: ' + q.FieldByName('estoque').AsString;
    lblMinimo.Caption := 'Mínimo: ' + q.FieldByName('minimo').AsString;
    lblCusto.Caption := 'Custo: ' + Dinheiro(q.FieldByName('custo').AsFloat);
    lblPreco.Caption := 'Preço de venda: ' + Dinheiro(q.FieldByName('preco').AsFloat);
  finally
    q.Free;
  end;

  grdPrecos.FixedRows := 0;
  PreencherGrade(grdPrecos, 'select t.nome as "Nome", t.ajuste as "Ajuste %", ' +
    'p.preco * (1 + t.ajuste / 100.0) as "Preco" ' +
    'from produtos p cross join tabelas_preco t where p.id=' + IntToStr(FId) + ' order by t.id');
  grdPrecos.Cells[0, 0] := 'Tabela';
  grdPrecos.Cells[2, 0] := 'Preço';
  if grdPrecos.RowCount = 1 then
    lblTabelas.Caption := 'Nenhuma tabela de preço cadastrada.'
  else
  begin
    lblTabelas.Caption := 'Preços por tabela';
    grdPrecos.Row := 1;
  end;

  grdCompras.FixedRows := 0;
  PreencherGrade(grdCompras, 'select c.data as "Data", f.nome as "Fornecedor", ' +
    'c.qtd as "Qtd", c.custo as "Custo" from compras c ' +
    'left join fornecedores f on f.id=c.fornecedor_id where c.produto_id=' +
    IntToStr(FId) + ' order by c.data desc, c.id desc');
  if grdCompras.RowCount = 1 then
    lblCompras.Caption := 'Nenhuma compra para este produto.'
  else
  begin
    lblCompras.Caption := 'Compras do produto';
    grdCompras.Row := 1;
  end;
  ActiveControl := grdPrecos;
end;

procedure TFrmFichaProduto.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmFichaProduto.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmFichaProduto.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmFichaProduto.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
