unit uFornecedor;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLFornecedor(const Filtro: string): string;
function SalvarFornecedor(Id: Integer; Anome: string; Adocumento: string; Atelefone: string; Aemail: string): Boolean;
procedure ExcluirFornecedor(Id: Integer);

implementation

uses
  uConexao;

function SQLFornecedor(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.telefone as "Telefone", t' +
    '.email as "E-mail" from fornecedores t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function MontarSQLFornecedor(Id: Integer; const Nome, Doc, Tel, Email: string): string;
begin
  if Id = 0 then
    Result := 'insert into fornecedores(nome,documento,telefone,email) values(' +
      QuotedStr(Nome) + ',' + QuotedStr(Doc) + ',' + QuotedStr(Tel) + ',' + QuotedStr(Email) + ')'
  else
    Result := 'update fornecedores set nome=' + QuotedStr(Nome) +
      ',documento=' + QuotedStr(Doc) +
      ',telefone=' + QuotedStr(Tel) +
      ',email=' + QuotedStr(Email) +
      ' where id=' + IntToStr(Id);
end;

function SalvarFornecedor(Id: Integer; Anome: string; Adocumento: string; Atelefone: string; Aemail: string): Boolean;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  Executar(MontarSQLFornecedor(Id, Anome, Adocumento, Atelefone, Aemail));
  Result := True;
end;

procedure ExcluirFornecedor(Id: Integer);
begin
  Executar('delete from fornecedores where id=' + IntToStr(Id));
end;

end.
