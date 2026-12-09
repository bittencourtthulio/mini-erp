unit uPontoCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPontoCaixa(const Filtro: string): string;
function SalvarPontoCaixa(Id: Integer; Anome: string; Aloja_id: string; Asituacao: string): Boolean;
procedure ExcluirPontoCaixa(Id: Integer);

implementation

uses
  uConexao;

function SQLPontoCaixa(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from lojas where id=t.loja_id) as "Lo' +
    'ja", t.situacao as "Situação" from caixas t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function MontarSQLPontoCaixa(Id: Integer; const Nome: string; LojaId: Integer; const Situacao: string): string;
begin
  if Id = 0 then
    Result := 'insert into caixas(nome,loja_id,situacao) values(' +
      QuotedStr(Nome) + ',' + IntToStr(LojaId) + ',' + QuotedStr(Situacao) + ')'
  else
    Result := 'update caixas set nome=' + QuotedStr(Nome) +
      ',loja_id=' + IntToStr(LojaId) +
      ',situacao=' + QuotedStr(Situacao) +
      ' where id=' + IntToStr(Id);
end;

function SalvarPontoCaixa(Id: Integer; Anome: string; Aloja_id: string; Asituacao: string): Boolean;
var
  loja: Integer;
begin
  Result := False;
  if Trim(Anome) = '' then
    Exit;
  loja := StrToIntDef(Trim(Aloja_id), -1);
  if (loja < 0) and (Trim(Aloja_id) <> '') then
    Exit;
  if loja < 0 then
    loja := 0;
  Executar(MontarSQLPontoCaixa(Id, Anome, loja, Asituacao));
  Result := True;
end;

procedure ExcluirPontoCaixa(Id: Integer);
begin
  Executar('delete from caixas where id=' + IntToStr(Id));
end;

end.
