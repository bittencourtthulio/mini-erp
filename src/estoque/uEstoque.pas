unit uEstoque;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function SQLPosicao(SomenteAbaixo: Boolean = False): string;
procedure EntradaEstoque(ProdutoId: Integer; Qtd: Double);

implementation

uses
  uConexao, uFormatacao, uMovimento;

function SQLPosicao(SomenteAbaixo: Boolean): string;
begin
  Result := 'select id as "Cod", nome as "Nome", estoque as "Estoque", minimo as "Minimo" from produtos';
  if SomenteAbaixo then
    Result := Result + ' where estoque < minimo';
  Result := Result + ' order by nome';
end;

procedure EntradaEstoque(ProdutoId: Integer; Qtd: Double);
begin
  if Qtd <= 0 then
    Exit;
  Executar('update produtos set estoque = estoque + ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(ProdutoId));
  RegistrarMovimento(ProdutoId, Qtd, 'E');
end;

end.
