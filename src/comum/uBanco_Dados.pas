unit uBanco_Dados;

{$mode delphi}{$H+}

interface

procedure CriarDadosVendas;

implementation

uses
  uConexao;

procedure CriarVendas1;
begin
  Executar('insert into pedidos values(1,1,''2026-09-02'',275.00,27.50,44.55,45.00,337.05,''FECHADO'',2,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(1,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-02'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(1,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-02'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(1,''2026-09-28'',337.05,1)');
  Executar('insert into pedidos values(2,2,''2026-09-05'',759.60,37.98,144.32,0.00,865.94,''FECHADO'',3,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(2,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-05'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(2,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-05'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(2,''2026-09-28'',865.94,1)');
  Executar('insert into pedidos values(3,3,''2026-09-08'',775.00,0.00,139.50,0.00,914.50,''FECHADO'',1,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(3,3,3,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-08'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(3,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-08'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(3,''2026-09-28'',914.50,1)');
  Executar('insert into pedidos values(4,4,''2026-09-11'',396.56,39.65,42.82,45.00,444.73,''FECHADO'',2,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(4,4,1,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-09-11'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(4,6,2,33.33)');
end;

procedure CriarVendas2;
begin
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-09-11'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(4,''2026-09-28'',444.73,1)');
  Executar('insert into pedidos values(5,5,''2026-09-14'',239.97,23.99,43.19,45.00,304.17,''FECHADO'',3,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(5,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-09-14'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(5,5,1,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-09-14'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(5,''2026-09-28'',304.17,1)');
  Executar('insert into pedidos values(6,3,''2026-09-17'',759.79,0.00,136.76,0.00,896.55,''FECHADO'',1,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(6,6,3,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-09-17'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(6,4,2,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-09-17'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(6,''2026-09-28'',896.55,1)');
  Executar('insert into pedidos values(7,1,''2026-09-20'',275.00,27.50,44.55,45.00,337.05,''FECHADO'',2,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(7,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-09-20'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(7,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-09-20'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(7,''2026-09-28'',337.05,1)');
  Executar('insert into pedidos values(8,4,''2026-09-23'',759.60,75.96,82.03,0.00,765.67,''FECHADO'',3,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(8,2,2,189.9)');
end;

procedure CriarVendas3;
begin
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-23'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(8,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-09-23'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(8,''2026-09-28'',765.67,1)');
  Executar('insert into pedidos values(9,1,''2026-10-02'',775.00,77.50,125.55,0.00,823.05,''FECHADO'',1,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(9,3,3,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-10-02'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(9,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-10-02'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(9,''2026-10-28'',823.05,1)');
  Executar('insert into pedidos values(10,2,''2026-10-05'',396.56,19.82,75.34,45.00,497.08,''FECHADO'',2,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(10,4,1,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-10-05'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(10,6,2,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-10-05'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(10,''2026-10-28'',497.08,1)');
  Executar('insert into pedidos values(11,3,''2026-10-08'',239.97,0.00,43.19,45.00,328.16,''FECHADO'',3,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(11,5,2,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-10-08'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(11,5,1,79.99)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(5,''2026-10-08'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(11,''2026-10-28'',328.16,1)');
end;

procedure CriarVendas4;
begin
  Executar('insert into pedidos values(12,4,''2026-10-11'',759.79,75.97,82.05,0.00,765.87,''FECHADO'',1,1)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(12,6,3,33.33)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(6,''2026-10-11'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(12,4,2,329.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(4,''2026-10-11'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(12,''2026-10-28'',765.87,1)');
  Executar('insert into pedidos values(13,5,''2026-10-14'',275.00,27.50,49.50,45.00,342.00,''FECHADO'',2,2)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(13,1,1,25.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(1,''2026-10-14'',1,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(13,3,1,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-10-14'',1,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(13,''2026-10-28'',342.00,1)');
  Executar('insert into pedidos values(14,3,''2026-10-17'',759.60,0.00,136.72,0.00,896.32,''FECHADO'',3,3)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(14,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-10-17'',2,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(14,2,2,189.9)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(2,''2026-10-17'',2,''S'')');
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(14,''2026-10-28'',896.32,1)');
  Executar('insert into pedidos values(15,1,''2026-10-20'',775.00,77.50,125.55,0.00,823.05,''FECHADO'',1,4)');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(15,3,3,250.0)');
  Executar('insert into movimentos(produto_id,data,qtd,tipo) values(3,''2026-10-20'',3,''S'')');
  Executar('insert into itens(pedido_id,produto_id,qtd,preco) values(15,1,1,25.0)');
end;

procedure CriarDadosVendas;
begin
  CriarVendas1;
  CriarVendas2;
  CriarVendas3;
  CriarVendas4;
end;

end.
