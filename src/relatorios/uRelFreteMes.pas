unit uRelFreteMes;

{$mode delphi}{$H+}

interface

function SQLRelFreteMes: string;

implementation

function SQLRelFreteMes: string;
begin
  Result := 'select strftime(''%m/%Y'', data) as "Mes", count(*) as "Pedidos com frete", ' +
    'round(sum(frete), 2) as "Total de frete" ' +
    'from pedidos where status = ''FECHADO'' and frete > 0 ' +
    'group by substr(data,1,7) order by substr(data,1,7)';
end;

end.