unit uDevolucao;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
function SQLDevolucoes: string;

implementation

uses
  uConexao, uFormatacao;

// confere que o produto foi vendido no pedido e que a soma devolvida nao passa do vendido
procedure ValidarDevolucao(PedidoId, ProdutoId: Integer; Qtd: Double);
var Vendido, Devolvido: Double;
begin
  if Qtd <= 0 then
    raise Exception.Create('Quantidade deve ser maior que zero.');
  Vendido := StrToFloatDef(Valor('select sum(qtd) from itens where pedido_id=' + IntToStr(PedidoId) +
    ' and produto_id=' + IntToStr(ProdutoId)), 0);
  if Vendido <= 0 then
    raise Exception.Create('Produto nao foi vendido nesse pedido.');
  Devolvido := StrToFloatDef(Valor('select sum(qtd) from devolucoes where pedido_id=' + IntToStr(PedidoId) +
    ' and produto_id=' + IntToStr(ProdutoId)), 0);
  if Devolvido + Qtd > Vendido then
    raise Exception.Create('Quantidade devolvida maior que a vendida no pedido.');
end;

procedure Devolver(PedidoId, ProdutoId, MotivoId: Integer; Qtd: Double);
begin
  ValidarDevolucao(PedidoId, ProdutoId, Qtd);
  IniciarLote;
  try
    Executar('insert into devolucoes(pedido_id,produto_id,motivo_id,data,qtd) values(' + IntToStr(PedidoId) + ',' +
      IntToStr(ProdutoId) + ',' + IntToStr(MotivoId) + ',' + QuotedStr(DataSQL(Date)) + ',' + NumeroSQL(Qtd) + ')');
    Executar('update produtos set estoque = estoque + ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(ProdutoId));
    ConfirmarLote;
  except
    DesfazerLote;
    raise;
  end;
end;

function SQLDevolucoes: string;
begin
  Result := 'select d.id as "Cod", d.data as "Data", d.pedido_id as "Pedido", p.nome as "Produto", d.qtd as "Qtd", m.nome as "Motivo" ' +
    'from devolucoes d join produtos p on p.id=d.produto_id left join motivos m on m.id=d.motivo_id order by d.id desc';
end;

end.
