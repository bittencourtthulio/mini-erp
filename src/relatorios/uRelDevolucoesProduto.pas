unit uRelDevolucoesProduto;

{$mode delphi}{$H+}

interface

function SQLRelDevolucoesProduto: string;

implementation

function SQLRelDevolucoesProduto: string;
begin
  Result := 'select p.nome as "Produto", count(d.id) as "Ocorrencias", sum(d.qtd) as "Qtd" ' +
    'from devolucoes d join produtos p on p.id = d.produto_id ' +
    'group by p.id, p.nome order by sum(d.qtd) desc, p.nome, p.id';
end;

end.
