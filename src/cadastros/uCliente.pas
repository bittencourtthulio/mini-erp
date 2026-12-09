unit uCliente;

// Arquivo em Windows-1252: não regrave em UTF-8.

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SalvarCliente(Id: Integer; Nome, Documento, UF, Tipo: string; Limite: Double): Boolean;
procedure ExcluirCliente(Id: Integer);
function SQLClientes(Filtro: string): string;

implementation

uses
  uConexao, uFormatacao;

function MontarSQLCliente(Id: Integer; const Nome, Documento, UF, Tipo: string; Limite: Double): string;
begin
  if Id = 0 then
    Result := 'insert into clientes(nome,documento,uf,tipo,limite) values(' + QuotedStr(Nome) + ',' +
      QuotedStr(Documento) + ',' + QuotedStr(UF) + ',' + QuotedStr(Tipo) + ',' + NumeroSQL(Limite) + ')'
  else
    Result := 'update clientes set nome=' + QuotedStr(Nome) + ', documento=' + QuotedStr(Documento) +
      ', uf=' + QuotedStr(UF) + ', tipo=' + QuotedStr(Tipo) + ', limite=' + NumeroSQL(Limite) +
      ' where id=' + IntToStr(Id);
end;

// Devolve False (sem gravar) se o nome estiver vazio ou o limite for negativo.
function SalvarCliente(Id: Integer; Nome, Documento, UF, Tipo: string; Limite: Double): Boolean;
begin
  Result := False;
  if Trim(Nome) = '' then
    Exit;
  if Limite < 0 then
    Exit;
  Executar(MontarSQLCliente(Id, Nome, Documento, UF, Tipo, Limite));
  Result := True;
end;

procedure ExcluirCliente(Id: Integer);
begin
  Executar('delete from clientes where id=' + IntToStr(Id));
end;

function SQLClientes(Filtro: string): string;
begin
  Result := 'select id as "Cod", nome as "Nome", documento as "CNPJ", uf as "UF", tipo as "Tipo", limite as "Limite" from clientes where nome like ' + QuotedStr('%' + Filtro + '%') + ' order by id';
end;

end.
