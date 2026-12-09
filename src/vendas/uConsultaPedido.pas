unit uConsultaPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPedidos(const Filtro: string): string;
function SQLItensPedido(Id: Integer): string;
procedure CancelarPedido(Id: Integer);

implementation

uses
  SQLDB, uConexao, uFormatacao;

function SQLPedidos(const Filtro: string): string;
begin
  Result := 'select p.id as "Cod", c.nome as "Cliente", p.data as "Data", p.total as "Total", p.status as "Status" ' +
    'from pedidos p join clientes c on c.id=p.cliente_id where c.nome like ' + QuotedStr('%' + Filtro + '%') +
    ' order by p.id desc';
end;

function SQLItensPedido(Id: Integer): string;
begin
  Result := 'select p.nome as "Produto", i.qtd as "Qtd", i.preco as "Preco", i.qtd * i.preco as "Valor" ' +
    'from itens i join produtos p on p.id=i.produto_id where i.pedido_id=' + IntToStr(Id);
end;

// devolve ao estoque cada item do pedido e registra a entrada no movimento
procedure EstornarEstoque(Id: Integer);
var q: TSQLQuery;
begin
  q := Consultar('select produto_id, qtd from itens where pedido_id=' + IntToStr(Id));
  try
    while not q.EOF do
    begin
      Executar('update produtos set estoque = estoque + ' + NumeroSQL(q.Fields[1].AsFloat) +
        ' where id=' + IntToStr(q.Fields[0].AsInteger));
      Executar('insert into movimentos(produto_id,data,qtd,tipo) values(' + IntToStr(q.Fields[0].AsInteger) + ',' +
        QuotedStr(DataSQL(Date)) + ',' + NumeroSQL(q.Fields[1].AsFloat) + ',''E'')');
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

// cancela o pedido, estorna o estoque e remove o titulo a receber ainda em aberto (o ja pago fica como registro)
procedure CancelarPedido(Id: Integer);
var Status: string;
begin
  if Valor('select count(*) from pedidos where id=' + IntToStr(Id)) = '0' then
    raise Exception.Create('Pedido inexistente.');
  Status := Valor('select status from pedidos where id=' + IntToStr(Id));
  if Status = 'CANCELADO' then
    raise Exception.Create('Pedido ja cancelado.');
  IniciarLote;
  try
    EstornarEstoque(Id);
    Executar('delete from receber where pago=0 and pedido_id=' + IntToStr(Id));
    Executar('update pedidos set status=''CANCELADO'' where id=' + IntToStr(Id));
    ConfirmarLote;
  except
    DesfazerLote;
    raise;
  end;
end;

end.
