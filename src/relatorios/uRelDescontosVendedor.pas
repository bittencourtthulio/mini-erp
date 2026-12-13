unit uRelDescontosVendedor;

{$mode delphi}{$H+}

interface

function SQLRelDescontosVendedor: string;

implementation

function SQLRelDescontosVendedor: string;
begin
  Result := 'select v.nome as "Nome", count(p.id) as "Pedidos", ' +
    'round(sum(p.subtotal), 2) as "Subtotal", ' +
    'round(coalesce(sum(p.desconto), 0), 2) as "Desconto", ' +
    'coalesce(100.0 * sum(p.desconto) / nullif(sum(p.subtotal), 0), 0.0) as "Desconto %" ' +
    'from vendedores v join pedidos p on p.vendedor_id = v.id ' +
    'where p.status = ''FECHADO'' ' +
    'group by v.id, v.nome order by "Desconto %" desc, v.nome, v.id';
end;

end.
