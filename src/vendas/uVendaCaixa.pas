unit uVendaCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function DescontoCaixa(const Forma: string; Subtotal: Double; PercentualCupom: Double = 0): Double;

implementation

// o caixa tem a sua própria regra de desconto
function DescontoCaixa(const Forma: string; Subtotal: Double; PercentualCupom: Double): Double;
begin
  Result := 0;
  if (Forma = 'Pix') or (Forma = 'Dinheiro') then
    Result := Round(Subtotal * 5) / 100;
  if Subtotal > 800 then
    Result := Result + 10;
  if (PercentualCupom > 0) and (Subtotal > 0) then
  begin
    Result := Result + Round(Subtotal * PercentualCupom) / 100;
    if Result > Subtotal then Result := Subtotal;
  end;
end;

end.
