unit uFuncionario;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLFuncionario(const Filtro: string): string;
function SalvarFuncionario(Id: Integer; Anome: string; Acargo: string; Asalario: string; Aadmissao: string; Asenha: string): Boolean;
procedure ExcluirFuncionario(Id: Integer);

implementation

uses
  md5, uConexao, uFormatacao;

function SQLFuncionario(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.cargo as "Cargo", t.salario as "Salario", t.admi' +
    'ssao as "Admissão" from funcionarios t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function JaEhHash(const S: string): Boolean;
var
  i: Integer;
begin
  Result := Length(S) = 32;
  for i := 1 to Length(S) do
    if not (S[i] in ['0'..'9', 'a'..'f']) then
      Result := False;
end;

// A senha nunca vai em texto puro: grava o MD5 (um hash ja pronto passa direto).
function HashSenha(const S: string): string;
begin
  if JaEhHash(S) then
    Result := S
  else
    Result := MD5Print(MD5String(S));
end;

// Salario vazio vale 0; texto invalido ou negativo e recusado.
function LerSalario(const S: string; out V: Double): Boolean;
begin
  V := 0;
  Result := True;
  if Trim(S) <> '' then
    Result := TryStrToFloat(Trim(S), V) and (V >= 0);
end;

function MontarSQLFuncionario(Id: Integer; const Nome, Cargo: string; Salario: Double;
  const Admissao, Senha: string): string;
begin
  if Id = 0 then
    Result := 'insert into funcionarios(nome,cargo,salario,admissao,senha) values(' +
      QuotedStr(Nome) + ',' + QuotedStr(Cargo) + ',' + NumeroSQL(Salario) + ',' +
      QuotedStr(Admissao) + ',' + QuotedStr(HashSenha(Senha)) + ')'
  else
  begin
    Result := 'update funcionarios set nome=' + QuotedStr(Nome) +
      ',cargo=' + QuotedStr(Cargo) +
      ',salario=' + NumeroSQL(Salario) +
      ',admissao=' + QuotedStr(Admissao);
    if Senha <> '' then
      Result := Result + ',senha' + '=' + QuotedStr(HashSenha(Senha));
    Result := Result + ' where id=' + IntToStr(Id);
  end;
end;

function SalvarFuncionario(Id: Integer; Anome: string; Acargo: string; Asalario: string; Aadmissao: string; Asenha: string): Boolean;
var
  sal: Double;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if not LerSalario(Asalario, sal) then
    Exit;
  if (Id = 0) and (Length(Asenha) = 0) then
    Exit;
  Executar(MontarSQLFuncionario(Id, Anome, Acargo, sal, Aadmissao, Asenha));
  Result := True;
end;

procedure ExcluirFuncionario(Id: Integer);
begin
  Executar('delete from funcionarios where id=' + IntToStr(Id));
end;

end.
