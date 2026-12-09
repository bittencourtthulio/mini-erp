unit uBanco_Dados2;

{$mode delphi}{$H+}

interface

procedure CriarDadosVendas2;

implementation

uses
  uConexao;

procedure CriarVendas5;
begin
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-10-20'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(15,''2026-10-28'',823.05,1)');
  Executar('insert into pedidos values(16,4,''2026-10-23'',396.56,39.65,42.82,45.00,444.73,''FECHADO'',2,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(16,4,1,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-10-23'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(16,6,2,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-10-23'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(16,''2026-10-28'',444.73,1)');
  Executar('insert into pedidos values(17,1,''2026-11-02'',239.97,23.99,38.87,45.00,299.85,''FECHADO'',3,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(17,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-11-02'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(17,5,1,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-11-02'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(17,''2026-11-28'',299.85,1)');
  Executar('insert into pedidos values(18,2,''2026-11-05'',759.79,37.98,144.36,0.00,866.17,''FECHADO'',1,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(18,6,3,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-11-05'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(18,4,2,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-11-05'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(18,''2026-11-28'',866.17,1)');
  Executar('insert into pedidos values(19,3,''2026-11-08'',275.00,0.00,49.50,45.00,369.50,''FECHADO'',2,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(19,1,1,25.0)');
end;

procedure CriarVendas6;
begin
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-11-08'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(19,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-11-08'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(19,''2026-11-28'',369.50,1)');
  Executar('insert into pedidos values(20,4,''2026-11-11'',759.60,75.96,82.03,0.00,765.67,''FECHADO'',3,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(20,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-11-11'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(20,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-11-11'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(20,''2026-11-28'',765.67,1)');
  Executar('insert into pedidos values(21,5,''2026-11-14'',775.00,77.50,139.50,0.00,837.00,''FECHADO'',1,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(21,3,3,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-11-14'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(21,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-11-14'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(21,''2026-11-28'',837.00,1)');
  Executar('insert into pedidos values(22,3,''2026-11-17'',396.56,0.00,71.38,45.00,512.94,''FECHADO'',2,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(22,4,1,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-11-17'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(22,6,2,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-11-17'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(22,''2026-11-28'',512.94,1)');
end;

procedure CriarVendas7;
begin
  Executar('insert into pedidos values(23,1,''2026-11-20'',239.97,23.99,38.87,45.00,299.85,''FECHADO'',3,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(23,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-11-20'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(23,5,1,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-11-20'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(23,''2026-11-28'',299.85,1)');
  Executar('insert into pedidos values(24,4,''2026-11-23'',759.79,75.97,82.05,0.00,765.87,''FECHADO'',1,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(24,6,3,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-11-23'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(24,4,2,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-11-23'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(24,''2026-11-28'',765.87,1)');
  Executar('insert into pedidos values(25,1,''2026-11-03'',1379.80,179.37,216.07,0.00,1416.50,''FECHADO'',2,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(25,3,4,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-11-03'',4,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(25,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-11-03'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(25,''2026-11-28'',1416.50,1)');
  Executar('insert into pedidos values(26,2,''2026-11-10'',1000.00,50.00,190.00,0.00,1140.00,''FECHADO'',3,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(26,3,4,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-11-10'',4,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(26,''2026-11-28'',1140.00,1)');
end;

procedure CriarVendas8;
begin
  Executar('insert into pedidos values(27,3,''2026-11-18'',289.97,0.00,52.19,45.00,387.16,''FECHADO'',1,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(27,5,3,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-11-18'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(27,1,2,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-11-18'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(27,''2026-11-28'',387.16,0)');
  Executar('insert into pedidos values(28,4,''2026-11-25'',1882.81,244.76,196.56,0.00,1834.61,''FECHADO'',2,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(28,4,5,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-11-25'',5,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(28,6,7,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-11-25'',7,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(28,''2026-11-28'',1834.61,0)');
  Executar('insert into pedidos values(29,5,''2026-12-01'',349.88,34.98,62.98,45.00,422.88,''FECHADO'',3,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(29,2,1,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-12-01'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(29,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-12-01'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(29,''2026-12-28'',422.88,0)');
end;

procedure CriarDadosVendas2;
begin
  CriarVendas5;
  CriarVendas6;
  CriarVendas7;
  CriarVendas8;
end;

end.
