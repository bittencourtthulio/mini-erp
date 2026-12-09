unit uProduto;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function SQLProduto(const Filtro: string): string;
function SalvarProduto(Id: Integer; Anome: string; Apreco: string; Aestoque: string; Aminimo: string; Acusto: string; Acodigo: string; Acategoria_id: string; Amarca_id: string): Boolean;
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

function TextoSQLProduto(Id: Integer): string;
begin
  if Id = 0 then
    Result := 'insert into produtos(nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) ' +
      'values(:nome,:preco,:estoque,:minimo,:custo,:codigo,:categoria_id,:marca_id)'
  else
    Result := 'update produtos set nome=:nome, preco=:preco, estoque=:estoque, minimo=:minimo, custo=:custo, codigo=:codigo, categoria_id=:categoria_id, marca_id=:marca_id ' +
      'where id=' + IntToStr(Id);
end;

// Texto vazio vale 0; texto invalido ou negativo e recusado.
function LerNaoNegativo(const S: string; out V: Double): Boolean;
begin
  V := 0;
  Result := True;
  if Trim(S) <> '' then
    Result := TryStrToFloat(Trim(S), V) and (V >= 0);
end;

// Preco, estoque, minimo e custo nao negativos; custo nao pode passar do preco.
function ValoresValidos(const Apreco, Aestoque, Aminimo, Acusto: string;
  out Preco, Estoque, Minimo, Custo: Double): Boolean;
begin
  Result := LerNaoNegativo(Apreco, Preco) and LerNaoNegativo(Aestoque, Estoque) and
    LerNaoNegativo(Aminimo, Minimo) and LerNaoNegativo(Acusto, Custo);
  if Result and (Custo > Preco) then
    Result := False;
end;

procedure PreencherParametros(q: TSQLQuery; const Nome, Codigo, CategoriaId, MarcaId: string;
  Preco, Estoque, Minimo, Custo: Double);
begin
  q.Params.ParamByName('nome').AsString := Trim(Nome);
  q.Params.ParamByName('preco').AsFloat := Preco;
  q.Params.ParamByName('estoque').AsFloat := Estoque;
  q.Params.ParamByName('minimo').AsFloat := Minimo;
  q.Params.ParamByName('custo').AsFloat := Custo;
  q.Params.ParamByName('codigo').AsString := Trim(Codigo);
  q.Params.ParamByName('categoria_id').AsInteger := StrToIntDef(CategoriaId, 0);
  q.Params.ParamByName('marca_id').AsInteger := StrToIntDef(MarcaId, 0);
end;

function SalvarProduto(Id: Integer; Anome: string; Apreco: string; Aestoque: string; Aminimo: string; Acusto: string; Acodigo: string; Acategoria_id: string; Amarca_id: string): Boolean;
var
  q: TSQLQuery;
  preco, estoque, minimo, custo: Double;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if not ValoresValidos(Apreco, Aestoque, Aminimo, Acusto, preco, estoque, minimo, custo) then
    Exit;
  q := TSQLQuery.Create(nil);
  try
    q.Database := Conexao;
    q.Transaction := Transacao;
    q.SQL.Text := TextoSQLProduto(Id);
    PreencherParametros(q, Anome, Acodigo, Acategoria_id, Amarca_id, preco, estoque, minimo, custo);
    q.ExecSQL;
    Transacao.CommitRetaining;
    Result := True;
  finally
    q.Free;
  end;
end;

procedure ExcluirProduto(Id: Integer);
begin
  if Id > 0 then
    Executar('delete from produtos where id=' + IntToStr(Id));
end;

end.
