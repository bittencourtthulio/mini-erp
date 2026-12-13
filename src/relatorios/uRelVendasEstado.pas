unit uRelVendasEstado;

{$mode delphi}{$H+}

interface

function SQLRelVendasEstado: string;

implementation

function SQLRelVendasEstado: string;
begin
  Result := 'select c.uf as "UF", count(*) as "Pedidos", ' +
    'round(sum(p.total), 2) as "Total" ' +
    'from pedidos p join clientes c on c.id = p.cliente_id ' +
    'where p.status = ''FECHADO'' ' +
    'group by c.uf order by "Total" desc, c.uf';
end;

end.
