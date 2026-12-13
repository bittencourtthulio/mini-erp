unit uFrmAgendaVencimentos;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB, Forms, Controls, StdCtrls, ExtCtrls, Grids, LCLType;

type
  TFrmAgendaVencimentos = class(TForm)
    pnlTopo: TPanel;
    lblTitulo: TLabel;
    lblResumo: TLabel;
    lblReceber: TLabel;
    grdReceber: TStringGrid;
    lblPagar: TLabel;
    grdPagar: TStringGrid;
    pnlRodape: TPanel;
    btnVoltar: TPanel;
    procedure FormShow(Sender: TObject);
    procedure btnVoltarClick(Sender: TObject);
    procedure BotaoEnter(Sender: TObject);
    procedure BotaoExit(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

var
  FrmAgendaVencimentos: TFrmAgendaVencimentos;

implementation

uses
  uConexao, uFormatacao;

{$R *.lfm}

procedure CarregarLista(Grade: TStringGrid; Rotulo: TLabel; const Titulo, SQL: string);
var
  q: TSQLQuery;
  Total: Currency;
  Linha, i: Integer;
begin
  Total := 0;
  q := Consultar(SQL);
  try
    Grade.FixedRows := 0;
    Grade.RowCount := 1;
    Grade.ColCount := q.FieldCount;
    for i := 0 to q.FieldCount - 1 do
      Grade.Cells[i, 0] := q.Fields[i].FieldName;

    while not q.EOF do
    begin
      Linha := Grade.RowCount;
      Grade.RowCount := Linha + 1;
      for i := 0 to q.FieldCount - 2 do
        Grade.Cells[i, Linha] := q.Fields[i].AsString;
      Grade.Cells[q.FieldCount - 1, Linha] := Dinheiro(q.FieldByName('Valor').AsCurrency);
      Total := Total + q.FieldByName('Valor').AsCurrency;
      q.Next;
    end;
    if Grade.RowCount > 1 then
    begin
      Grade.FixedRows := 1;
      Grade.Row := 1;
    end;
    AjustarColunas(Grade);
    Rotulo.Caption := Titulo + '  |  Total: ' + Dinheiro(Total);
    if Grade.RowCount = 1 then
      Rotulo.Caption := Rotulo.Caption + '  |  Nenhum vencimento no período';
  finally
    q.Free;
  end;
end;

procedure TFrmAgendaVencimentos.FormShow(Sender: TObject);
var
  Hoje: TDateTime;
  Filtro: string;
begin
  Hoje := Date;
  lblResumo.Caption := 'Em aberto de ' + FormatDateTime('dd/mm/yyyy', Hoje) +
    ' a ' + FormatDateTime('dd/mm/yyyy', Hoje + 7);
  Filtro := ' where t.pago=0 and t.vencimento between ' + QuotedStr(DataSQL(Hoje)) +
    ' and ' + QuotedStr(DataSQL(Hoje + 7)) + ' order by t.vencimento, t.id';

  CarregarLista(grdReceber, lblReceber, 'A receber',
    'select t.id as "Cod", c.nome as "Cliente", t.vencimento as "Vencimento", ' +
    't.valor as "Valor" from receber t left join pedidos p on p.id=t.pedido_id ' +
    'left join clientes c on c.id=p.cliente_id' + Filtro);
  CarregarLista(grdPagar, lblPagar, 'A pagar',
    'select t.id as "Cod", t.fornecedor as "Fornecedor", t.vencimento as "Vencimento", ' +
    't.valor as "Valor" from pagar t' + Filtro);
  ActiveControl := grdReceber;
end;

procedure TFrmAgendaVencimentos.btnVoltarClick(Sender: TObject);
begin
  Close;
end;

procedure TFrmAgendaVencimentos.BotaoEnter(Sender: TObject);
begin
  TPanel(Sender).Color := $001ca6ea;
end;

procedure TFrmAgendaVencimentos.BotaoExit(Sender: TObject);
begin
  TPanel(Sender).Color := $00eae7e1;
end;

procedure TFrmAgendaVencimentos.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key in [VK_ESCAPE, VK_RETURN] then
  begin
    Key := 0;
    Close;
  end;
end;

end.
