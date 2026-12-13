unit uRelVendasMarca;

{$mode delphi}{$H+}

interface

function SQLRelVendasMarca: string;

implementation

function SQLRelVendasMarca: string;
begin
  Result := 'select m.nome as "Nome", sum(i.qtd) as "Qtd", ' +
    'round(sum(i.qtd * i.preco), 2) as "Total" ' +
    'from itens i join pedidos p on p.id = i.pedido_id ' +
    'join produtos pr on pr.id = i.produto_id ' +
    'join marcas m on m.id = pr.marca_id ' +
    'where p.status = ''FECHADO'' ' +
    'group by m.id, m.nome order by "Total" desc, m.nome, m.id';
end;

end.
