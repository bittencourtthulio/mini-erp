unit uProduto;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLProduto(const Filtro: string): string;
function SQLConsultaPreco(const Filtro: string): string;
function SalvarProduto(Id: Integer; Anome: string; Apreco: string; Aestoque: string; Aminimo: string; Acusto: string; Acodigo: string; Acategoria_id: string; Amarca_id: string): Boolean;
function ProdutoTemMovimento(Id: Integer): Boolean;
procedure ExcluirProduto(Id: Integer);

implementation

uses
  uConexao;

function SQLProduto(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.preco as "Preco", t.estoque as "Estoque", t.mini' +
    'mo as "Mínimo", t.custo as "Custo", t.codigo as "Código de barras", (select nome from cate' +
    'gorias where id=t.categoria_id) as "Categoria", (select nome from marcas where id=t.marca_' +
    'id) as "Marca" from produtos t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function SQLConsultaPreco(const Filtro: string): string;
var
  Termo: string;
begin
  Termo := QuotedStr(Trim(Filtro));
  Result := 'select id as "Cod", nome as "Nome", codigo as "Código de barras", ' +
    'preco as "Preco", estoque as "Estoque" from produtos ' +
    'where codigo = ' + Termo + ' or instr(lower(nome), lower(' + Termo + ')) > 0 ' +
    'order by (codigo = ' + Termo + ') desc, nome, id';
end;

function SalvarProduto(Id: Integer; Anome: string; Apreco: string; Aestoque: string; Aminimo: string; Acusto: string; Acodigo: string; Acategoria_id: string; Amarca_id: string): Boolean;
var
  q: TSQLQuery;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  q := TSQLQuery.Create(nil);
  try
    q.Database := Conexao;
    q.Transaction := Transacao;
    if Id = 0 then
      q.SQL.Text := 'insert into produtos(nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) ' +
        'values(:nome,:preco,:estoque,:minimo,:custo,:codigo,:categoria_id,:marca_id)'
    else
      q.SQL.Text := 'update produtos set nome=:nome, preco=:preco, estoque=:estoque, minimo=:minimo, custo=:custo, codigo=:codigo, categoria_id=:categoria_id, marca_id=:marca_id ' +
        'where id=' + IntToStr(Id);
    q.Params.ParamByName('nome').AsString := Trim(Anome);
    q.Params.ParamByName('preco').AsFloat := StrToFloatDef(Apreco, 0);
    q.Params.ParamByName('estoque').AsFloat := StrToFloatDef(Aestoque, 0);
    q.Params.ParamByName('minimo').AsFloat := StrToFloatDef(Aminimo, 0);
    q.Params.ParamByName('custo').AsFloat := StrToFloatDef(Acusto, 0);
    q.Params.ParamByName('codigo').AsString := Trim(Acodigo);
    q.Params.ParamByName('categoria_id').AsInteger := StrToIntDef(Acategoria_id, 0);
    q.Params.ParamByName('marca_id').AsInteger := StrToIntDef(Amarca_id, 0);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

function ProdutoTemMovimento(Id: Integer): Boolean;
begin
  Result := Valor('select exists(select 1 from itens where produto_id=' + IntToStr(Id) +
    ') or exists(select 1 from compras where produto_id=' + IntToStr(Id) + ')') = '1';
end;

procedure ExcluirProduto(Id: Integer);
begin
  if (Id > 0) and not ProdutoTemMovimento(Id) then
    Executar('delete from produtos where id=' + IntToStr(Id));
end;

end.
