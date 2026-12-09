unit uCalculoPedido;

{$mode delphi}{$H+}

// Regra OFICIAL de total de pedido, sem tela e sem variaveis globais.
// Tela de pedido, nota fiscal, relatorio, orcamento e caixa usam esta unit.

interface

type
  TTotaisPedido = record
    Subtotal: Double;
    Desconto: Double;
    Imposto: Double;
    Frete: Double;
    Total: Double;
  end;

const
  FRETE_FIXO = 45;
  FRETE_GRATIS_A_PARTIR_DE = 500;

// aliquota de imposto por UF
function AliquotaUF(const UF: string): Double;
// desconto (truncado em centavos), imposto (truncado) e frete sobre um subtotal
function CalcularPedido(const TipoCliente, UF: string; Subtotal: Double): TTotaisPedido;

implementation

uses
  SysUtils, uDesconto;

function AliquotaUF(const UF: string): Double;
begin
  if (UF = 'SP') or (UF = 'MG') then
    Result := 0.18
  else if UF = 'RJ' then
    Result := 0.20
  else
    Result := 0.12;
end;

function CalcularPedido(const TipoCliente, UF: string; Subtotal: Double): TTotaisPedido;
var
  Base: Double;
begin
  Result.Subtotal := Subtotal;
  // trunca, NAO arredonda
  Result.Desconto := Int(Subtotal * PercentualDesconto(TipoCliente, Subtotal) * 100) / 100;
  Base := Subtotal - Result.Desconto;
  Result.Imposto := Int(Base * AliquotaUF(UF) * 100) / 100;
  if Base < FRETE_GRATIS_A_PARTIR_DE then
    Result.Frete := FRETE_FIXO
  else
    Result.Frete := 0;
  Result.Total := Subtotal - Result.Desconto + Result.Imposto + Result.Frete;
end;

end.
