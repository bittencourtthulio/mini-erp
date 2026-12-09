unit uBanco_Estrutura;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure CriarBanco;

implementation

uses
  uConexao, uBanco_Dados, uBanco_Dados2;

procedure CriarTabelas1;
begin
  Executar('create table clientes(id integer primary key, nome text, documento text, uf text, tipo text, limite real)');
  Executar('create table pedidos(id integer primary key, cliente_id integer, data text, subtotal real, desconto ' +
    'real, imposto real, frete real, total real, status text, vendedor_id integer, forma_id integer)');
  Executar('create table itens(id integer primary key, pedido_id integer, produto_id integer, qtd real, preco real)');
  Executar('create table receber(id integer primary key, pedido_id integer, vencimento text, valor real, pago integer)');
  Executar('create table movimentos(id integer primary key, produto_id integer, data text, qtd real, tipo text)');
  Executar('create table notas(id integer primary key, pedido_id integer, numero integer, valor real, icms real)');
  Executar('create table compras(id integer primary key, fornecedor_id integer, produto_id integer, data text, q' +
    'td real, custo real)');
  Executar('create table devolucoes(id integer primary key, pedido_id integer, produto_id integer, motivo_id int' +
    'eger, data text, qtd real)');
  Executar('create table produtos(id integer primary key, nome text, preco real, estoque real, minimo real, cust' +
    'o real, codigo text, categoria_id integer, marca_id integer)');
  Executar('create table fornecedores(id integer primary key, nome text, documento text, telefone text, email text)');
  Executar('create table vendedores(id integer primary key, nome text, comissao real, telefone text, loja_id integer)');
  Executar('create table transportadoras(id integer primary key, nome text, documento text, prazo real)');
  Executar('create table categorias(id integer primary key, nome text, margem real)');
  Executar('create table marcas(id integer primary key, nome text)');
  Executar('create table unidades(id integer primary key, nome text, descricao text)');
  Executar('create table formas_pagamento(id integer primary key, nome text, taxa real)');
  Executar('create table condicoes(id integer primary key, nome text, parcelas real, dias real)');
  Executar('create table cidades(id integer primary key, nome text, uf text)');
end;

procedure CriarTabelas2;
begin
  Executar('create table bancos(id integer primary key, nome text, agencia text, conta text)');
  Executar('create table lojas(id integer primary key, nome text, cidade_id integer, documento text)');
  Executar('create table caixas(id integer primary key, nome text, loja_id integer, situacao text)');
  Executar('create table funcionarios(id integer primary key, nome text, cargo text, salario real, admissao text, senha text)');
  Executar('create table centros_custo(id integer primary key, nome text)');
  Executar('create table campanhas(id integer primary key, nome text, produto_id integer, desconto real, inicio text, fim text)');
  Executar('create table cupons(id integer primary key, nome text, desconto real, validade text)');
  Executar('create table tabelas_preco(id integer primary key, nome text, ajuste real)');
  Executar('create table motivos(id integer primary key, nome text)');
  Executar('create table pagar(id integer primary key, fornecedor text, vencimento text, valor real, pago text)');
end;

procedure CriarCadastros1;
begin
  Executar('insert into clientes values(1,''Construtora Horizonte'',''11222333000144'',''SP'',''A'',20000)');
  Executar('insert into clientes values(2,''Mercado Boa Vista'',''22333444000155'',''RJ'',''B'',8000)');
  Executar('insert into clientes values(3,''Oficina do Joao'',''33444555000166'',''MG'',''C'',3000)');
  Executar('insert into clientes values(4,''Casa das Tintas'',''44555666000177'',''PR'',''A'',15000)');
  Executar('insert into clientes values(5,''Condominio Jardim'',''55666777000188'',''RJ'',''A'',5000)');
  Executar('insert into clientes values(6,''Consumidor final'',''00000000000000'',''SP'',''C'',100000)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(1,''Para' +
    'fuso sextavado cx'',25.0,400,50,14.2,''7890000000001'',1,1)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(2,''Cabo' +
    ' eletrico 100m'',189.9,60,10,131.0,''7890000000002'',2,2)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(3,''Fura' +
    'deira 650W'',250.0,25,5,158.0,''7890000000003'',5,3)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(4,''Tint' +
    'a acrilica 18L'',329.9,40,8,241.0,''7890000000004'',4,4)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(5,''Torn' +
    'eira cromada'',79.99,120,20,47.5,''7890000000005'',3,5)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(6,''Disj' +
    'untor 40A'',33.33,3,15,19.9,''7890000000006'',2,2)');
  Executar('insert into produtos(id,nome,preco,estoque,minimo,custo,codigo,categoria_id,marca_id) values(7,''Mang' +
    'ueira jardim 30m'',89.9,18,4,52.0,''7890000000007'',3,5)');
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Atacado Central'',''10111222000133'',''1' +
    '133334444'',''vendas@atacadocentral.exemplo'')');
end;

procedure CriarCadastros2;
begin
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Distribuidora Norte'',''20111222000144' +
    ''',''2122223333'',''pedidos@dnorte.exemplo'')');
  Executar('insert into fornecedores(nome,documento,telefone,email) values(''Metalúrgica Aliança'',''30111222000155' +
    ''',''3135556666'',''contato@alianca.exemplo'')');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Ana Souza'',3,''11911110000'',1)');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Bruno Lima'',2.5,''11922220000'',1)');
  Executar('insert into vendedores(nome,comissao,telefone,loja_id) values(''Carla Dias'',2,''11933330000'',2)');
  Executar('insert into transportadoras(nome,documento,prazo) values(''Rápido Sul'',''40111222000166'',3)');
  Executar('insert into transportadoras(nome,documento,prazo) values(''Expresso Minas'',''50111222000177'',5)');
  Executar('insert into categorias(nome,margem) values(''Ferragens'',40)');
  Executar('insert into categorias(nome,margem) values(''Elétrica'',35)');
  Executar('insert into categorias(nome,margem) values(''Hidráulica'',38)');
  Executar('insert into categorias(nome,margem) values(''Tintas'',30)');
  Executar('insert into categorias(nome,margem) values(''Ferramentas'',45)');
  Executar('insert into marcas(nome) values(''Fixtop'')');
  Executar('insert into marcas(nome) values(''Voltz'')');
  Executar('insert into marcas(nome) values(''Brava'')');
  Executar('insert into marcas(nome) values(''Corais do Sul'')');
  Executar('insert into marcas(nome) values(''Hidromax'')');
  Executar('insert into unidades(nome,descricao) values(''UN'',''Unidade'')');
  Executar('insert into unidades(nome,descricao) values(''CX'',''Caixa'')');
  Executar('insert into unidades(nome,descricao) values(''KG'',''Quilo'')');
end;

procedure CriarCadastros3;
begin
  Executar('insert into unidades(nome,descricao) values(''MT'',''Metro'')');
  Executar('insert into formas_pagamento(nome,taxa) values(''Boleto'',1.2)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Pix'',0)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Cartão'',3.1)');
  Executar('insert into formas_pagamento(nome,taxa) values(''Dinheiro'',0)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''À vista'',1,0)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''30 dias'',1,30)');
  Executar('insert into condicoes(nome,parcelas,dias) values(''30/60/90'',3,30)');
  Executar('insert into cidades(nome,uf) values(''Santos'',''SP'')');
  Executar('insert into cidades(nome,uf) values(''Niterói'',''RJ'')');
  Executar('insert into cidades(nome,uf) values(''Contagem'',''MG'')');
  Executar('insert into cidades(nome,uf) values(''Londrina'',''PR'')');
  Executar('insert into bancos(nome,agencia,conta) values(''Banco do Vale'',''0012'',''44551-2'')');
  Executar('insert into bancos(nome,agencia,conta) values(''Cooperativa Serra'',''3301'',''9087-0'')');
  Executar('insert into lojas(nome,cidade_id,documento) values(''Matriz Centro'',1,''11999888000100'')');
  Executar('insert into lojas(nome,cidade_id,documento) values(''Filial Praia'',2,''11999888000283'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa 01'',1,''Aberto'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa 02'',1,''Fechado'')');
  Executar('insert into caixas(nome,loja_id,situacao) values(''Caixa praia'',2,''Fechado'')');
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Davi Rocha'',''Balconista'',2200,''2022-03-01'',''1234'')');
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Elisa Prado'',''Caixa'',2350,''2023-08-15'',''1234'')');
  Executar('insert into funcionarios(nome,cargo,salario,admissao,senha) values(''Fabio Melo'',''Estoquista'',2100,''2024-01-10'',''abc'')');
end;

procedure CriarCadastros4;
begin
  Executar('insert into centros_custo(nome) values(''Loja'')');
  Executar('insert into centros_custo(nome) values(''Logística'')');
  Executar('insert into centros_custo(nome) values(''Administrativo'')');
  Executar('insert into campanhas(nome,produto_id,desconto,inicio,fim) values(''Semana da furadeira'',3,10,''2026-12-01'',''2026-12-07'')');
  Executar('insert into campanhas(nome,produto_id,desconto,inicio,fim) values(''Tinta de fim de ano'',4,6,''2026-12-10'',''2026-12-31'')');
  Executar('insert into cupons(nome,desconto,validade) values(''BEMVINDO'',5,''2026-12-31'')');
  Executar('insert into cupons(nome,desconto,validade) values(''OBRA10'',10,''2027-03-31'')');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Varejo'',0)');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Construtor'',-7)');
  Executar('insert into tabelas_preco(nome,ajuste) values(''Atacado'',-12)');
  Executar('insert into motivos(nome) values(''Defeito'')');
  Executar('insert into motivos(nome) values(''Produto errado'')');
  Executar('insert into motivos(nome) values(''Desistência'')');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(1,1,''2026-10-05'',200,14.2)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(2,2,''2026-10-12'',40,131.0)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(3,3,''2026-11-02'',15,158.0)');
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(1,4,''2026-11-20'',20,241.0)');
  Executar('insert into devolucoes(pedido_id,produto_id,motivo_id,data,qtd) values(1,3,1,''2026-11-06'',1)');
end;

procedure CriarPagar;
begin
  Executar('insert into pagar(fornecedor,vencimento,valor,pago) values(''Atacado Central'',''2026-12-10'',1850.00,0)');
  Executar('insert into pagar(fornecedor,vencimento,valor,pago) values(''Distribuidora Norte'',''2026-12-20'',720.50,0)');
end;

procedure CriarBanco;
begin
  CriarTabelas1;
  CriarTabelas2;
  CriarCadastros1;
  CriarCadastros2;
  CriarCadastros3;
  CriarCadastros4;
  CriarDadosVendas;
  CriarDadosVendas2;
  CriarPagar;
end;

end.
