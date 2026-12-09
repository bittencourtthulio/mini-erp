unit uVendaCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils, uCalculoPedido;

const
  CLIENTE_CONSUMIDOR_FINAL = 6;

// totais da venda de balcao: a regra oficial do pedido, para o consumidor final
function TotaisCaixa(Subtotal: Double): TTotaisPedido;

implementation

uses
  uFuncoes;

function TotaisCaixa(Subtotal: Double): TTotaisPedido;
begin
  Result := CalcularPedido(PegaTipo(CLIENTE_CONSUMIDOR_FINAL), PegaUF(CLIENTE_CONSUMIDOR_FINAL), Subtotal);
end;

end.
