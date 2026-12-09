unit uOrcamento;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;

implementation

uses
  uFuncoes, uCalculoPedido;

function TotalOrcamento(ClienteId: Integer; Subtotal: Double): Double;
begin
  Result := CalcularPedido(PegaTipo(ClienteId), PegaUF(ClienteId), Subtotal).Total;
end;

end.
