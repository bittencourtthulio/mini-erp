unit uRelClientes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes;

procedure RelatorioClientes(Saida: TStrings);

implementation

uses
  uRelBase, uCliente;

procedure RelatorioClientes(Saida: TStrings);
begin
  ListarConsulta(Saida, 'CLIENTES', SQLClientes(''));
end;

end.
