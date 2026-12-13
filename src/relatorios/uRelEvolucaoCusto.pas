unit uRelEvolucaoCusto;

{$mode delphi}{$H+}

interface

function SQLRelEvolucaoCusto: string;

implementation

function SQLRelEvolucaoCusto: string;
begin
  Result := 'select coalesce(p.nome, ''Produto #'' || c.produto_id) as "Produto", ' +
    'c.data as "Data", c.qtd as "Qtd", c.custo as "Custo", ' +
    'round(100.0 * (c.custo - c.anterior) / nullif(c.anterior, 0), 2) as "Variação %" ' +
    'from (select id, produto_id, data, qtd, custo, ' +
    'lag(custo) over (partition by produto_id order by data, id) as anterior ' +
    'from compras) c left join produtos p on p.id = c.produto_id ' +
    'order by "Produto", c.produto_id, c.data, c.id';
end;

end.
