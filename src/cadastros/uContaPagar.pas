unit uContaPagar;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLContaPagar(const Filtro: string): string;
function SalvarContaPagar(Id: Integer; Afornecedor: string; Avencimento: string; Avalor: string; Apago: string): Boolean;
procedure ExcluirContaPagar(Id: Integer);

implementation

uses
  uConexao, uFormatacao, uLog, uCampanha;

function SQLContaPagar(const Filtro: string): string;
begin
  Result := 'select t.id as "Cod", t.fornecedor as "Fornecedor", t.vencimento as "Vencimento", t.valor ' +
    'as "Valor", t.pago as "Pago" from pagar t' +
    ' where t.fornecedor like ' + QuotedStr('%' + Filtro + '%') + ' order by t.id';
end;

function ContaValida(const Afornecedor, Avencimento, Avalor, Apago: string; out Valor: Double): Boolean;
var
  venc: TDateTime;
begin
  Valor := 0;
  Result := (Trim(Afornecedor) <> '') and DataISOValida(Avencimento, venc) and
    TryStrToFloat(Trim(Avalor), Valor) and (Valor > 0) and ((Apago = '0') or (Apago = '1'));
end;

function MontarSQLConta(Id: Integer; const Afornecedor, Avencimento, Apago: string; Valor: Double): string;
begin
  if Id = 0 then
    Result := 'insert into pagar(fornecedor,vencimento,valor,pago) values(' +
      QuotedStr(Afornecedor) + ',' + QuotedStr(Avencimento) + ',' +
      NumeroSQL(Valor) + ',' + QuotedStr(Apago) + ')'
  else
    Result := 'update pagar set fornecedor=' + QuotedStr(Afornecedor) +
      ',vencimento=' + QuotedStr(Avencimento) +
      ',valor=' + NumeroSQL(Valor) +
      ',pago=' + QuotedStr(Apago) +
      ' where id=' + IntToStr(Id);
end;

function SalvarContaPagar(Id: Integer; Afornecedor: string; Avencimento: string; Avalor: string; Apago: string): Boolean;
var
  v: Double;
begin
  Result := False;
  if not ContaValida(Afornecedor, Avencimento, Avalor, Apago, v) then
    Exit;
  Executar(MontarSQLConta(Id, Afornecedor, Avencimento, Apago, v));
  Registrar('gravacao em pagar');
  Result := True;
end;

procedure ExcluirContaPagar(Id: Integer);
begin
  Executar('delete from pagar where id=' + IntToStr(Id));
  Registrar('exclusao em pagar');
end;

end.
