unit uPedido;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// valida, recalcula os totais pela regra oficial (CalcularPedido) e grava pedido, itens,
// estoque e titulo em um unico lote. Devolve o id do pedido. Os totais recebidos sao
// conferidos pela regra oficial: o que vale e o recalculo.
function GravarPedido(ClienteId: Integer; const Itens: array of Integer; const Qtds: array of Double;
  Subtotal, Desconto, Imposto, Frete, Total: Double): Integer;

implementation

uses
  uConexao, uFormatacao, uFuncoes, uContasReceber, uCalculoPedido;

procedure ValidarPedido(ClienteId: Integer; const Itens: array of Integer; const Qtds: array of Double);
var i: Integer;
begin
  if Valor('select count(*) from clientes where id=' + IntToStr(ClienteId)) = '0' then
    raise Exception.Create('Cliente inexistente.');
  if (Length(Itens) = 0) or (Length(Itens) <> Length(Qtds)) then
    raise Exception.Create('Pedido sem itens.');
  for i := 0 to High(Itens) do
  begin
    if Qtds[i] <= 0 then
      raise Exception.Create('Quantidade deve ser maior que zero.');
    if Valor('select count(*) from produtos where id=' + IntToStr(Itens[i])) = '0' then
      raise Exception.Create('Produto inexistente: ' + IntToStr(Itens[i]));
  end;
end;

function SubtotalItens(const Itens: array of Integer; const Qtds: array of Double): Double;
var i: Integer;
begin
  Result := 0;
  for i := 0 to High(Itens) do
    Result := Result + Qtds[i] * PrecoProduto(Itens[i]);
end;

procedure GravarCabecalho(Id, ClienteId: Integer; const T: TTotaisPedido);
begin
  Executar('insert into pedidos(id,cliente_id,data,subtotal,desconto,imposto,frete,total,status) values(' +
    IntToStr(Id) + ',' + IntToStr(ClienteId) + ',' + QuotedStr(DataSQL(Date)) + ',' + NumeroSQL(T.Subtotal) + ',' +
    NumeroSQL(T.Desconto) + ',' + NumeroSQL(T.Imposto) + ',' + NumeroSQL(T.Frete) + ',' + NumeroSQL(T.Total) +
    ',''FECHADO'')');
end;

procedure GravarItens(Id: Integer; const Itens: array of Integer; const Qtds: array of Double);
var i: Integer;
begin
  for i := 0 to High(Itens) do
  begin
    Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(' + IntToStr(Id) + ',' +
      IntToStr(Itens[i]) + ',' + NumeroSQL(Qtds[i]) + ',' + NumeroSQL(PrecoProduto(Itens[i])) + ')');
    BaixaEstoque(Itens[i], Qtds[i]);
  end;
end;

function GravarPedido(ClienteId: Integer; const Itens: array of Integer; const Qtds: array of Double;
  Subtotal, Desconto, Imposto, Frete, Total: Double): Integer;
var T: TTotaisPedido;
begin
  ValidarPedido(ClienteId, Itens, Qtds);
  T := CalcularPedido(PegaTipo(ClienteId), PegaUF(ClienteId), SubtotalItens(Itens, Qtds));
  Result := ProximoId('pedidos');
  IniciarLote;
  try
    GravarCabecalho(Result, ClienteId, T);
    GravarItens(Result, Itens, Qtds);
    GerarTitulo(Result, T.Total);
    ConfirmarLote;
  except
    DesfazerLote;
    raise;
  end;
end;

end.
