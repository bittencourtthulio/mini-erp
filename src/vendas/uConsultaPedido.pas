unit uConsultaPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPedidos(const Filtro, DataInicial, DataFinal: string): string;
function SQLPedidosCliente(ClienteId: Integer): string;
function SQLItensPedido(Id: Integer): string;
function SQLRepetirPedido(Id: Integer): string;
procedure CancelarPedido(Id: Integer);

implementation

uses
  uConexao;

function SQLPedidos(const Filtro, DataInicial, DataFinal: string): string;
begin
  Result := 'select p.id as "Cod", c.nome as "Cliente", p.data as "Data", p.total as "Total", p.status as "Status" ' +
    'from pedidos p join clientes c on c.id=p.cliente_id where c.nome like ' + QuotedStr('%' + Filtro + '%');
  if DataInicial <> '' then
    Result := Result + ' and p.data >= ' + QuotedStr(DataInicial);
  if DataFinal <> '' then
    Result := Result + ' and p.data <= ' + QuotedStr(DataFinal);
  Result := Result + ' order by p.id desc';
end;

function SQLPedidosCliente(ClienteId: Integer): string;
begin
  Result := 'select id as "Número", data as "Data", total as "Total", status as "Status" ' +
    'from pedidos where cliente_id=' + IntToStr(ClienteId) + ' order by id desc';
end;

function SQLItensPedido(Id: Integer): string;
begin
  Result := 'select p.nome as "Produto", i.qtd as "Qtd", i.preco as "Preco", i.qtd * i.preco as "Valor" ' +
    'from itens i join produtos p on p.id=i.produto_id where i.pedido_id=' + IntToStr(Id);
end;

function SQLRepetirPedido(Id: Integer): string;
begin
  Result := 'select p.cliente_id, i.produto_id, i.qtd from pedidos p ' +
    'join itens i on i.pedido_id=p.id where p.id=' + IntToStr(Id) + ' order by i.id';
end;

// cancela o pedido (o estoque e o título continuam como estão)
procedure CancelarPedido(Id: Integer);
begin
  try
    Executar('update pedidos set status=''CANCELADO'' where id=' + IntToStr(Id));
  except
  end;
end;

end.
