unit uCupom;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLCupom(const Filtro: string): string;
function SalvarCupom(Id: Integer; Anome: string; Adesconto: string; Avalidade: string): Boolean;
procedure ExcluirCupom(Id: Integer);

implementation

uses
  uConexao, uFormatacao;

function SQLCupom(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Código", t.desconto as "Desconto %", t.validade as "Valid' +
    'ade" from cupons t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

// Desconto vazio vale 0; texto invalido ou fora de 0..100 e recusado.
function LerDesconto(const S: string; out V: Double): Boolean;
begin
  V := 0;
  Result := True;
  if Trim(S) <> '' then
    Result := TryStrToFloat(Trim(S), V) and (V >= 0) and (V <= 100);
end;

function MontarSQLCupom(Id: Integer; const Nome: string; Desconto: Double; const Validade: string): string;
begin
  if Id = 0 then
    Result := 'insert into cupons(nome,desconto,validade) values(' +
      QuotedStr(Nome) + ',' + NumeroSQL(Desconto) + ',' + QuotedStr(Validade) + ')'
  else
    Result := 'update cupons set nome=' + QuotedStr(Nome) +
      ',desconto=' + NumeroSQL(Desconto) +
      ',validade=' + QuotedStr(Validade) +
      ' where id=' + IntToStr(Id);
end;

function SalvarCupom(Id: Integer; Anome: string; Adesconto: string; Avalidade: string): Boolean;
var
  desc: Double;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if not LerDesconto(Adesconto, desc) then
    Exit;
  Executar(MontarSQLCupom(Id, Anome, desc, Avalidade));
  Result := True;
end;

procedure ExcluirCupom(Id: Integer);
begin
  Executar('delete from cupons where id=' + IntToStr(Id));
end;

end.
