unit uRelDefinicoes;

{$mode delphi}{$H+}

// Definicao de cada relatorio: nome, grupo, descricao, colunas especiais e a consulta.

interface

function DefQuantidade: Integer;
function DefNome(Indice: Integer): string;
function DefGrupo(Indice: Integer): string;
function DefDescricao(Indice: Integer): string;
function DefRotulo(Indice: Integer): string;
function DefGrafico(Indice: Integer): string;
function DefSomar(Indice: Integer): string;
function DefSQL(Indice: Integer): string;

implementation

uses
  uCliente, uContasReceber, uRelMaisVendidos, uRelVendasMes, uRelVendedor,
  uRelCategoria, uRelPagamento, uRelMargem, uRelSemGiro, uRelValorEstoque, uRelCompras, uRelFluxo,
  uRelInadimplencia, uRelDevolucoes;

type
  TDefinicao = record
    Nome, Grupo, Descricao: string;
    Rotulo, Grafico, Somar: string;  // nomes de colunas
  end;

const
  TOTAL_RELATORIOS = 16;
  DEFS_A: array[0..7] of TDefinicao = (
    (Nome: 'Conferência de vendas'; Grupo: 'Vendas'; Descricao: 'Total gravado em cada pedido comparado com o recalculado'; Rotulo: ''; Grafico: ''; Somar: ''),
    (Nome: 'Vendas por mês'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados e ticket médio em cada mês'; Rotulo: 'Mes'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Vendas por vendedor'; Grupo: 'Vendas'; Descricao: 'Quanto cada um vendeu e a comissão devida'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Comissao'),
    (Nome: 'Vendas por categoria'; Grupo: 'Vendas'; Descricao: 'Que linha de produto traz mais receita'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Qtd,Total'),
    (Nome: 'Formas de pagamento'; Grupo: 'Vendas'; Descricao: 'Como o cliente paga e quanto custam as taxas'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Taxa paga'),
    (Nome: 'Curva ABC de produtos'; Grupo: 'Vendas'; Descricao: 'A concentra 80% da receita, B os 15% seguintes, C o restante'; Rotulo: 'Produto'; Grafico: 'Receita'; Somar: 'Receita'),
    (Nome: 'Reposição de estoque'; Grupo: 'Estoque'; Descricao: 'Produtos abaixo do mínimo e quanto comprar'; Rotulo: 'Produto'; Grafico: 'Comprar'; Somar: 'Comprar'),
    (Nome: 'Valor do estoque'; Grupo: 'Estoque'; Descricao: 'Dinheiro parado na loja, a custo e a preço de venda'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Custo,Valor')
  );

function DefQuantidade: Integer;
begin
  Result := TOTAL_RELATORIOS;
end;

const
  DEFS_B: array[0..7] of TDefinicao = (
    (Nome: 'Margem por produto'; Grupo: 'Estoque'; Descricao: 'Da menor para a maior margem sobre o preço de venda'; Rotulo: 'Produto'; Grafico: 'Margem %'; Somar: ''),
    (Nome: 'Produtos sem giro'; Grupo: 'Estoque'; Descricao: 'Sem venda desde 1º de novembro'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Valor'),
    (Nome: 'Compras por fornecedor'; Grupo: 'Estoque'; Descricao: 'Volume comprado de cada fornecedor'; Rotulo: 'Fornecedor'; Grafico: 'Total'; Somar: 'Compras,Total'),
    (Nome: 'Devoluções por motivo'; Grupo: 'Estoque'; Descricao: 'Por que a mercadoria voltou'; Rotulo: 'Nome'; Grafico: 'Ocorrencias'; Somar: 'Ocorrencias,Qtd'),
    (Nome: 'Contas a receber'; Grupo: 'Financeiro'; Descricao: 'Títulos em aberto por vencimento'; Rotulo: ''; Grafico: ''; Somar: 'Valor'),
    (Nome: 'Fluxo de caixa previsto'; Grupo: 'Financeiro'; Descricao: 'Entradas e saídas em aberto, dia a dia'; Rotulo: ''; Grafico: ''; Somar: 'Entradas,Saidas'),
    (Nome: 'Títulos vencidos'; Grupo: 'Financeiro'; Descricao: 'O que já deveria ter sido recebido'; Rotulo: 'Cliente'; Grafico: 'Valor'; Somar: 'Valor'),
    (Nome: 'Carteira de clientes'; Grupo: 'Cadastros'; Descricao: 'Clientes, tipo de desconto e limite de crédito'; Rotulo: 'Nome'; Grafico: 'Limite'; Somar: 'Limite')
  );

function Definicao(Indice: Integer): TDefinicao;
begin
  if Indice < 8 then
    Result := DEFS_A[Indice]
  else
    Result := DEFS_B[Indice - 8];
end;

function DefNome(Indice: Integer): string;
begin
  Result := Definicao(Indice).Nome;
end;

function DefGrupo(Indice: Integer): string;
begin
  Result := Definicao(Indice).Grupo;
end;

function DefDescricao(Indice: Integer): string;
begin
  Result := Definicao(Indice).Descricao;
end;

function DefRotulo(Indice: Integer): string;
begin
  Result := Definicao(Indice).Rotulo;
end;

function DefGrafico(Indice: Integer): string;
begin
  Result := Definicao(Indice).Grafico;
end;

function DefSomar(Indice: Integer): string;
begin
  Result := Definicao(Indice).Somar;
end;

function SQLVendas(Indice: Integer): string;
begin
  case Indice of
    1: Result := SQLRelVendasMes;
    2: Result := SQLRelVendedor;
    3: Result := SQLRelCategoria;
    4: Result := SQLRelPagamento;
    5: Result := SQLRelMaisVendidos;
  else
    Result := '';
  end;
end;

function SQLEstoque(Indice: Integer): string;
begin
  case Indice of
    6: Result := 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo", minimo*2-estoque as "Comprar" ' +
         'from produtos where estoque < minimo order by 4 desc';
    7: Result := SQLRelValorEstoque;
    8: Result := SQLRelMargem;
    9: Result := SQLRelSemGiro;
    10: Result := SQLRelCompras;
    11: Result := SQLRelDevolucoes;
  else
    Result := '';
  end;
end;

function SQLOutros(Indice: Integer): string;
begin
  case Indice of
    12: Result := SQLReceber;
    13: Result := SQLRelFluxo;
    14: Result := SQLRelInadimplencia;
    15: Result := SQLClientes('');
  else
    Result := '';
  end;
end;

function DefSQL(Indice: Integer): string;
begin
  Result := SQLVendas(Indice);
  if Result = '' then
    Result := SQLEstoque(Indice);
  if Result = '' then
    Result := SQLOutros(Indice);
end;

end.
