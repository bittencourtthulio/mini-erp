unit uRelVendasLoja;

{$mode delphi}{$H+}

interface

function SQLRelVendasLoja: string;

implementation

function SQLRelVendasLoja: string;
begin
  Result := 'select l.nome as "Nome", count(p.id) as "Pedidos", ' +
    'round(coalesce(sum(p.total), 0), 2) as "Total" ' +
    'from lojas l left join vendedores v on v.loja_id = l.id ' +
    'left join pedidos p on p.vendedor_id = v.id and p.status = ''FECHADO'' ' +
    'group by l.id, l.nome order by "Total" desc, l.nome, l.id';
end;

end.
