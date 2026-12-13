unit uReposicao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLRepor: string;
function SQLSugestaoCompra: string;

implementation

const
  BaseReposicao = 'select id, nome, estoque, minimo, (minimo * 2 - estoque) as comprar ' +
    'from produtos where estoque < minimo';

function SQLRepor: string;
begin
  Result := 'select nome, estoque, minimo, comprar from (' + BaseReposicao + ') r';
end;

function SQLSugestaoCompra: string;
begin
  Result := 'select coalesce(f.nome, ''sem compra anterior'') as "Fornecedor", ' +
    'r.nome as "Produto", r.estoque as "Saldo", r.minimo as "Mínimo", r.comprar as "Comprar" ' +
    'from (' + BaseReposicao + ') r left join fornecedores f on f.id = ' +
    '(select c.fornecedor_id from compras c where c.produto_id = r.id ' +
    'order by c.data desc, c.id desc limit 1) ' +
    'order by f.id is null, f.nome, f.id, r.nome, r.id';
end;

end.
