unit uVendaCaixa;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function DescontoCaixa(const Forma: string; Subtotal: Double; PercentualCupom: Double = 0): Double;

function GerarReciboCaixa(PedidoId: Integer): string;

implementation

uses
  Classes, SQLDB, uConexao, uConfig, uFormatacao;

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

function GerarReciboCaixa(PedidoId: Integer): string;
var
  Linhas: TStringList;
  Q: TSQLQuery;
  Total, Desconto: Double;
begin
  Linhas := TStringList.Create;
  try
    Q := Consultar('select strftime(''%d/%m/%Y'', p.data) as dia, p.total, p.desconto, ' +
      'f.nome as forma, pr.nome as produto, i.qtd, i.preco ' +
      'from pedidos p join itens i on i.pedido_id = p.id ' +
      'join produtos pr on pr.id = i.produto_id ' +
      'join formas_pagamento f on f.id = p.forma_id ' +
      'where p.id = ' + IntToStr(PedidoId) + ' order by i.id');
    try
      if Q.EOF then
        raise Exception.Create('Dados da venda não encontrados.');
      Linhas.Add('RECIBO DE VENDA - NÃO É DOCUMENTO FISCAL');
      Linhas.Add('Pedido: ' + IntToStr(PedidoId));
      Linhas.Add('Data: ' + Q.FieldByName('dia').AsString);
      Linhas.Add('Forma de pagamento: ' + Q.FieldByName('forma').AsString);
      Linhas.Add('');
      Linhas.Add('Itens');
      Total := Q.FieldByName('total').AsFloat;
      Desconto := Q.FieldByName('desconto').AsFloat;
      while not Q.EOF do
      begin
        Linhas.Add(Q.FieldByName('produto').AsString + ' - ' +
          FloatToStr(Q.FieldByName('qtd').AsFloat) + ' x ' +
          Dinheiro(Q.FieldByName('preco').AsFloat));
        Q.Next;
      end;
      Linhas.Add('');
      Linhas.Add('Desconto: ' + Dinheiro(Desconto));
      Linhas.Add('Total: ' + Dinheiro(Total));
    finally
      Q.Free;
    end;
    Result := PastaDados + 'recibo_' + IntToStr(PedidoId) + '.txt';
    Linhas.SaveToFile(Result);
  finally
    Linhas.Free;
  end;
end;

end.
