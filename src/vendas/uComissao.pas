unit uComissao;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

// comissao dos pedidos do mes (aaaa-mm), sem os cancelados
function ComissaoVendedor(const Mes: string): Double;

implementation

uses
  uConexao;

const
  LIMITE_FAIXA = 1500;
  PERC_FAIXA_ALTA = 0.03;
  PERC_FAIXA_BASE = 0.02;

function ComissaoVendedor(const Mes: string): Double;
var q: TSQLQuery;
begin
  Result := 0;
  q := Consultar('select total from pedidos where data like ' + QuotedStr(Mes + '%') +
    ' and coalesce(status,'''') <> ''CANCELADO''');
  try
    while not q.EOF do
    begin
      if q.Fields[0].AsFloat > LIMITE_FAIXA then
        Result := Result + q.Fields[0].AsFloat * PERC_FAIXA_ALTA
      else
        Result := Result + q.Fields[0].AsFloat * PERC_FAIXA_BASE;
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

end.
