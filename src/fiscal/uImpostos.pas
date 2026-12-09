unit uImpostos;

// Arquivo em Windows-1252: não regrave em UTF-8.

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

// calculo usado pela nota fiscal: levanta excecao se o pedido nao existe, nao tem itens ou ja tem nota
function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;

implementation

uses
  uConexao, uFuncoes, uCalculoPedido;

procedure ValidarNota(PedidoId: Integer);
begin
  if Valor('select count(*) from pedidos where id=' + IntToStr(PedidoId)) = '0' then
    raise Exception.Create('Pedido inexistente.');
  if Valor('select count(*) from itens where pedido_id=' + IntToStr(PedidoId)) = '0' then
    raise Exception.Create('Pedido sem itens.');
  if Valor('select count(*) from notas where pedido_id=' + IntToStr(PedidoId)) <> '0' then
    raise Exception.Create('Ja existe nota para o pedido.');
end;

function SubtotalPedido(PedidoId: Integer): Double;
var q: TSQLQuery;
begin
  Result := 0;
  q := Consultar('select qtd, preco from itens where pedido_id=' + IntToStr(PedidoId));
  try
    while not q.EOF do
    begin
      Result := Result + q.Fields[0].AsFloat * q.Fields[1].AsFloat;
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

function CalculaNota(PedidoId: Integer; var ICMS: Double): Double;
var cli: Integer; t: TTotaisPedido;
begin
  ValidarNota(PedidoId);
  cli := StrToInt(Valor('select cliente_id from pedidos where id=' + IntToStr(PedidoId)));
  // mesma regra oficial do pedido: o valor da nota e o total do pedido
  t := CalcularPedido(PegaTipo(cli), PegaUF(cli), SubtotalPedido(PedidoId));
  ICMS := t.Imposto;
  Result := t.Total;
end;

end.
