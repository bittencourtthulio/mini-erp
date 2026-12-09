unit uInventario;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);

implementation

uses
  uConexao, uFormatacao;

procedure AjustarInventario(ProdutoId: Integer; Contado: Double);
begin
  if Contado < 0 then
    raise Exception.Create('Quantidade contada nao pode ser negativa');
  if Valor('select count(*) from produtos where id=' + IntToStr(ProdutoId)) = '0' then
    raise Exception.Create('Produto inexistente');
  Executar('update produtos set estoque=' + NumeroSQL(Contado) + ' where id=' + IntToStr(ProdutoId));
end;

end.
