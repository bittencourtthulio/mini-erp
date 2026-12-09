unit uCampanha;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLCampanha(const Filtro: string): string;
function DataISOValida(const S: string; out D: TDateTime): Boolean;
function SalvarCampanha(Id: Integer; Anome: string; Aproduto_id: string; Adesconto: string; Ainicio: string; Afim: string): Boolean;
procedure ExcluirCampanha(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog;

function SQLCampanha(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.nome as "Nome", (select nome from produtos where id=t.produto_id) ' +
    'as "Produto", t.desconto as "Desconto %", t.inicio as "Início", t.fim as "Fim" from campan' +
    'has t' +
    ' where t.nome like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

// Data no formato aaaa-mm-dd (o mesmo gravado no banco).
function DataISOValida(const S: string; out D: TDateTime): Boolean;
begin
  D := 0;
  Result := (Length(S) = 10) and (S[5] = '-') and (S[8] = '-') and
    TryEncodeDate(StrToIntDef(Copy(S, 1, 4), 0), StrToIntDef(Copy(S, 6, 2), 0),
      StrToIntDef(Copy(S, 9, 2), 0), D);
end;

function ProdutoExiste(const Aproduto_id: string): Boolean;
var
  pid: Integer;
begin
  pid := StrToIntDef(Trim(Aproduto_id), 0);
  Result := (pid > 0) and (StrToIntDef(Valor('select count(*) from produtos where id=' + IntToStr(pid)), 0) > 0);
end;

function CampanhaValida(const Anome, Aproduto_id, Adesconto, Ainicio, Afim: string; out Desc: Double): Boolean;
var
  di, df: TDateTime;
begin
  Desc := 0;
  Result := (Trim(Anome) <> '') and ProdutoExiste(Aproduto_id) and
    TryStrToFloat(Trim(Adesconto), Desc) and (Desc >= 0) and (Desc <= 100) and
    DataISOValida(Ainicio, di) and DataISOValida(Afim, df) and (di <= df);
end;

function MontarSQLCampanha(Id: Integer; const Anome, Aproduto_id, Ainicio, Afim: string; Desc: Double): string;
begin
  if Id = 0 then
    Result := 'insert into campanhas(nome,produto_id,desconto,inicio,fim) values(' +
      QuotedStr(Anome) + ',' + IntToStr(StrToIntDef(Trim(Aproduto_id), 0)) + ',' +
      NumeroSQL(Desc) + ',' + QuotedStr(Ainicio) + ',' + QuotedStr(Afim) + ')'
  else
    Result := 'update campanhas set nome=' + QuotedStr(Anome) +
      ',produto_id=' + IntToStr(StrToIntDef(Trim(Aproduto_id), 0)) +
      ',desconto=' + NumeroSQL(Desc) +
      ',inicio=' + QuotedStr(Ainicio) +
      ',fim=' + QuotedStr(Afim) +
      ' where id=' + IntToStr(Id);
end;

function SalvarCampanha(Id: Integer; Anome: string; Aproduto_id: string; Adesconto: string; Ainicio: string; Afim: string): Boolean;
var
  desc: Double;
begin
  Result := False;
  if not CampanhaValida(Anome, Aproduto_id, Adesconto, Ainicio, Afim, desc) then
    Exit;
  Executar(MontarSQLCampanha(Id, Anome, Aproduto_id, Ainicio, Afim, desc));
  Registrar('gravacao em campanhas');
  Result := True;
end;

procedure ExcluirCampanha(Id: Integer);
begin
  Executar('delete from campanhas where id=' + IntToStr(Id));
  Registrar('exclusao em campanhas');
end;

end.
