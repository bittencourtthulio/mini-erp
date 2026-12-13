unit uRelVendasCliente;

{$mode delphi}{$H+}

interface

function SQLRelVendasCliente: string;

implementation

function SQLRelVendasCliente: string;
begin
  Result := 'select c.nome as "Nome", count(*) as "Pedidos", ' +
    'round(sum(p.total), 2) as "Total", round(avg(p.total), 2) as "Ticket medio" ' +
    'from pedidos p join clientes c on c.id = p.cliente_id ' +
    'where p.status = ''FECHADO'' ' +
    'group by c.id, c.nome order by "Total" desc, c.nome, c.id';
end;

end.
