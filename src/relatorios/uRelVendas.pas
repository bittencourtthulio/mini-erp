unit uRelVendas;

// Arquivo em Windows-1252: não regrave em UTF-8.

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, SQLDB;

procedure RelatorioVendas(Saida: TStrings);

implementation

uses
  uConexao, uFuncoes, uComissao, uCalculoPedido;

function SubtotalPedido(PedidoId: Integer): Double;
var
  qi: TSQLQuery;
begin
  Result := 0;
  qi := Consultar('select qtd, preco from itens where pedido_id=' + IntToStr(PedidoId));
  try
    while not qi.EOF do
    begin
      Result := Result + qi.Fields[0].AsFloat * qi.Fields[1].AsFloat;
      qi.Next;
    end;
  finally
    qi.Free;
  end;
end;

// recalcula pela regra oficial do pedido, escreve a linha e devolve o total recalculado
function LinhaPedido(Saida: TStrings; q: TSQLQuery): Double;
var
  ClienteId: Integer;
begin
  ClienteId := q.Fields[1].AsInteger;
  Result := CalcularPedido(PegaTipo(ClienteId), PegaUF(ClienteId),
    SubtotalPedido(q.Fields[0].AsInteger)).Total;
  Saida.Add(q.Fields[0].AsString + ' | ' + NomeCliente(ClienteId) + ' | ' +
    Formata1(q.Fields[2].AsFloat) + ' | ' + Formata1(Result));
end;

procedure RelatorioVendas(Saida: TStrings);
var
  q: TSQLQuery;
  geral: Double;
begin
  Saida.Add('RELATORIO DE VENDAS');
  Saida.Add('Pedido | Cliente | Gravado | Recalculado');
  geral := 0;
  q := Consultar('select id, cliente_id, total from pedidos order by id desc');
  try
    while not q.EOF do
    begin
      geral := geral + LinhaPedido(Saida, q);
      q.Next;
    end;
  finally
    q.Free;
  end;
  Saida.Add('TOTAL GERAL: ' + Formata1(geral));
  Saida.Add('Comissao de dezembro: ' + Formata1(ComissaoVendedor('2026-12')));
end;

end.
