unit uTransportadora;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLTransportadora(const Filtro: string): string;
function SalvarTransportadora(Id: Integer; Anome: string; Adocumento: string; Aprazo: string): Boolean;
procedure ExcluirTransportadora(Id: Integer);

implementation

uses
  uConexao, uFormatacao;

function SQLTransportadora(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", t.documento as "CNPJ", t.prazo as "Prazo em dias" ' +
    'from transportadoras t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

// Prazo vazio vale 0; texto invalido ou negativo e recusado.
function LerPrazo(const S: string; out V: Double): Boolean;
begin
  V := 0;
  Result := True;
  if Trim(S) <> '' then
    Result := TryStrToFloat(Trim(S), V) and (V >= 0);
end;

function MontarSQLTransportadora(Id: Integer; const Nome, Doc: string; Prazo: Double): string;
begin
  if Id = 0 then
    Result := 'insert into transportadoras(nome,documento,prazo) values(' +
      QuotedStr(Nome) + ',' + QuotedStr(Doc) + ',' + NumeroSQL(Prazo) + ')'
  else
    Result := 'update transportadoras set nome=' + QuotedStr(Nome) +
      ',documento=' + QuotedStr(Doc) +
      ',prazo=' + NumeroSQL(Prazo) +
      ' where id=' + IntToStr(Id);
end;

function SalvarTransportadora(Id: Integer; Anome: string; Adocumento: string; Aprazo: string): Boolean;
var
  prazo: Double;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  if not LerPrazo(Aprazo, prazo) then
    Exit;
  Executar(MontarSQLTransportadora(Id, Anome, Adocumento, prazo));
  Result := True;
end;

procedure ExcluirTransportadora(Id: Integer);
begin
  Executar('delete from transportadoras where id=' + IntToStr(Id));
end;

end.
