unit uPromocao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// preco com a campanha (tabela campanhas) vigente do produto na data; sem campanha, o proprio preco
function PrecoPromocional(ProdutoId: Integer; Preco: Double; Data: TDateTime): Double;

implementation

uses
  uConexao, uFormatacao;

function PrecoPromocional(ProdutoId: Integer; Preco: Double; Data: TDateTime): Double;
var Desc: Double;
begin
  Desc := StrToFloatDef(Valor('select max(desconto) from campanhas where produto_id=' + IntToStr(ProdutoId) +
    ' and inicio <= ' + QuotedStr(DataSQL(Data)) + ' and fim >= ' + QuotedStr(DataSQL(Data))), 0);
  if Desc < 0 then
    Desc := 0;
  if Desc > 100 then
    Desc := 100;
  Result := Preco - Preco * Desc / 100;
end;

end.
