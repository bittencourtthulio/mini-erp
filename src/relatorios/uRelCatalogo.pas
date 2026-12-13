unit uRelCatalogo;

{$mode delphi}{$H+}

// Catalogo dos relatorios: de onde vem cada um e como deve ser apresentado.

interface

uses
  SysUtils, Classes, SQLDB;

type
  TTipoColuna = (tcTexto, tcNumero, tcDinheiro, tcPercentual, tcData, tcClasse);

  TCelula = record
    Texto: string;
    Numero: Double;
  end;

  TResumo = record
    Valor, Legenda: string;
    Alerta: Boolean;
  end;

  TDadosRelatorio = record
    Titulo, Descricao: string;
    Colunas: array of string;
    Tipos: array of TTipoColuna;
    Totalizar: array of Boolean;
    Linhas: array of array of TCelula;
    Destacar: array of Boolean;
    Resumos: array of TResumo;
    ColunaRotulo, ColunaGrafico: Integer;  // -1 = sem grafico
    TituloGrafico: string;
  end;

function QuantidadeRelatorios: Integer;
function NomeRelatorio(Indice: Integer): string;
function GrupoRelatorio(Indice: Integer): string;
function SQLRelatorio(Indice: Integer): string;
procedure MontarRelatorio(Indice: Integer; out Dados: TDadosRelatorio);
function FormatarCelula(Tipo: TTipoColuna; const Celula: TCelula): string;

implementation

uses
  uConexao, uCliente, uContasReceber, uRelVendas, uRelMaisVendidos, uRelVendasMes, uRelVendedor,
  uRelCategoria, uRelPagamento, uRelMargem, uRelSemGiro, uRelValorEstoque, uRelCompras, uRelFluxo,
  uRelInadimplencia, uRelDevolucoes, uRelVendasCliente, uRelVendasLoja, uRelVendasMarca,
  uRelDescontosVendedor, uRelFreteMes, uRelDevolucoesProduto, uRelPagarFornecedor, uRelLimiteCredito, uRelVendasEstado, uRelEvolucaoCusto;

type
  TDefinicao = record
    Nome, Grupo, Descricao: string;
    Rotulo, Grafico, Somar: string;  // nomes de colunas
  end;

const
  TOTAL_RELATORIOS = 26;
  DEFINICOES: array[0..TOTAL_RELATORIOS - 1] of TDefinicao = (
    (Nome: 'Conferência de vendas'; Grupo: 'Vendas'; Descricao: 'Total gravado em cada pedido comparado com o recalculado'; Rotulo: ''; Grafico: ''; Somar: ''),
    (Nome: 'Vendas por mês'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados e ticket médio em cada mês'; Rotulo: 'Mes'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Vendas por vendedor'; Grupo: 'Vendas'; Descricao: 'Quanto cada um vendeu e a comissão devida'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Comissao'),
    (Nome: 'Vendas por categoria'; Grupo: 'Vendas'; Descricao: 'Que linha de produto traz mais receita'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Qtd,Total'),
    (Nome: 'Formas de pagamento'; Grupo: 'Vendas'; Descricao: 'Como o cliente paga e quanto custam as taxas'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total,Taxa paga'),
    (Nome: 'Curva ABC de produtos'; Grupo: 'Vendas'; Descricao: 'A concentra 80% da receita, B os 15% seguintes, C o restante'; Rotulo: 'Produto'; Grafico: 'Receita'; Somar: 'Receita'),
    (Nome: 'Vendas por cliente'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados e ticket médio por cliente'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Vendas por loja'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados por loja do vendedor'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Vendas por marca'; Grupo: 'Vendas'; Descricao: 'Quantidade e valor dos itens de pedidos fechados por marca'; Rotulo: 'Nome'; Grafico: 'Total'; Somar: 'Qtd,Total'),
    (Nome: 'Descontos por vendedor'; Grupo: 'Vendas'; Descricao: 'Descontos sobre o subtotal dos pedidos fechados por vendedor'; Rotulo: 'Nome'; Grafico: 'Desconto %'; Somar: 'Pedidos,Subtotal,Desconto'),
    (Nome: 'Frete cobrado por mês'; Grupo: 'Vendas'; Descricao: 'Frete cobrado nos pedidos fechados de cada mês'; Rotulo: 'Mes'; Grafico: 'Total de frete'; Somar: 'Pedidos com frete,Total de frete'),
    (Nome: 'Vendas por estado'; Grupo: 'Vendas'; Descricao: 'Pedidos fechados por UF do cliente'; Rotulo: 'UF'; Grafico: 'Total'; Somar: 'Pedidos,Total'),
    (Nome: 'Reposição de estoque'; Grupo: 'Estoque'; Descricao: 'Produtos abaixo do mínimo e quanto comprar'; Rotulo: 'Produto'; Grafico: 'Comprar'; Somar: 'Comprar'),
    (Nome: 'Valor do estoque'; Grupo: 'Estoque'; Descricao: 'Dinheiro parado na loja, a custo e a preço de venda'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Custo,Valor'),
    (Nome: 'Margem por produto'; Grupo: 'Estoque'; Descricao: 'Da menor para a maior margem sobre o preço de venda'; Rotulo: 'Produto'; Grafico: 'Margem %'; Somar: ''),
    (Nome: 'Produtos sem giro'; Grupo: 'Estoque'; Descricao: 'Sem venda desde 1º de novembro'; Rotulo: 'Produto'; Grafico: 'Valor'; Somar: 'Estoque,Valor'),
    (Nome: 'Compras por fornecedor'; Grupo: 'Estoque'; Descricao: 'Volume comprado de cada fornecedor'; Rotulo: 'Fornecedor'; Grafico: 'Total'; Somar: 'Compras,Total'),
    (Nome: 'Devoluções por motivo'; Grupo: 'Estoque'; Descricao: 'Por que a mercadoria voltou'; Rotulo: 'Nome'; Grafico: 'Ocorrencias'; Somar: 'Ocorrencias,Qtd'),
    (Nome: 'Devoluções por produto'; Grupo: 'Estoque'; Descricao: 'Produtos em ordem decrescente de quantidade devolvida'; Rotulo: 'Produto'; Grafico: 'Qtd'; Somar: 'Ocorrencias,Qtd'),
    (Nome: 'Evolução do custo de compra'; Grupo: 'Estoque'; Descricao: 'Variação do custo unitário em relação à compra anterior do mesmo produto'; Rotulo: ''; Grafico: ''; Somar: ''),
    (Nome: 'Contas a receber'; Grupo: 'Financeiro'; Descricao: 'Títulos em aberto por vencimento'; Rotulo: ''; Grafico: ''; Somar: 'Valor'),
    (Nome: 'Fluxo de caixa previsto'; Grupo: 'Financeiro'; Descricao: 'Entradas e saídas em aberto, dia a dia'; Rotulo: ''; Grafico: ''; Somar: 'Entradas,Saidas'),
    (Nome: 'Títulos vencidos'; Grupo: 'Financeiro'; Descricao: 'O que já deveria ter sido recebido'; Rotulo: 'Cliente'; Grafico: 'Valor'; Somar: 'Valor'),
    (Nome: 'Contas a pagar por fornecedor'; Grupo: 'Financeiro'; Descricao: 'Contas em aberto, próximo vencimento e valor por fornecedor'; Rotulo: 'Fornecedor'; Grafico: 'Valor'; Somar: 'Contas,Valor'),
    (Nome: 'Limite de crédito utilizado'; Grupo: 'Financeiro'; Descricao: 'Clientes com mais de 80% do limite utilizado estão destacados'; Rotulo: ''; Grafico: ''; Somar: 'Limite,Em aberto,Disponivel'),
    (Nome: 'Carteira de clientes'; Grupo: 'Cadastros'; Descricao: 'Clientes, tipo de desconto e limite de crédito'; Rotulo: 'Nome'; Grafico: 'Limite'; Somar: 'Limite')
  );

function QuantidadeRelatorios: Integer;
begin
  Result := TOTAL_RELATORIOS;
end;

function NomeRelatorio(Indice: Integer): string;
begin
  Result := DEFINICOES[Indice].Nome;
end;

function GrupoRelatorio(Indice: Integer): string;
begin
  Result := DEFINICOES[Indice].Grupo;
end;

function SQLRelatorio(Indice: Integer): string;
begin
  case Indice of
    1: Result := SQLRelVendasMes;
    2: Result := SQLRelVendedor;
    3: Result := SQLRelCategoria;
    4: Result := SQLRelPagamento;
    5: Result := SQLRelMaisVendidos;
    6: Result := SQLRelVendasCliente;
    7: Result := SQLRelVendasLoja;
    8: Result := SQLRelVendasMarca;
    9: Result := SQLRelDescontosVendedor;
    10: Result := SQLRelFreteMes;
    11: Result := SQLRelVendasEstado;
    12: Result := 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo", minimo*2-estoque as "Comprar" ' +
         'from produtos where estoque < minimo order by 4 desc';
    13: Result := SQLRelValorEstoque;
    14: Result := SQLRelMargem;
    15: Result := SQLRelSemGiro;
    16: Result := SQLRelCompras;
    17: Result := SQLRelDevolucoes;
    18: Result := SQLRelDevolucoesProduto;
    19: Result := SQLRelEvolucaoCusto;
    20: Result := SQLReceber;
    21: Result := SQLRelFluxo;
    22: Result := SQLRelInadimplencia;
    23: Result := SQLRelPagarFornecedor;
    24: Result := SQLRelLimiteCredito;
    25: Result := SQLClientes('');
  else
    Result := '';
  end;
end;

function TipoDaColuna(const Nome: string): TTipoColuna;
const
  DINHEIRO = ',Total,Total de frete,Subtotal,Desconto,Receita,Custo,Valor,Preco,Comissao,Limite,Em aberto,Disponivel,Ticket medio,Taxa paga,Entradas,Saidas,';
  NUMERO = ',Qtd,Pedidos,Pedidos com frete,Compras,Contas,Ocorrencias,Estoque,Saldo,Minimo,Comprar,';
begin
  if Pos(',' + Nome + ',', DINHEIRO) > 0 then Result := tcDinheiro
  else if Pos('%', Nome) > 0 then Result := tcPercentual
  else if Pos(',' + Nome + ',', NUMERO) > 0 then Result := tcNumero
  else if (Nome = 'Data') or (Nome = 'Vencimento') then Result := tcData
  else if Nome = 'Classe' then Result := tcClasse
  else Result := tcTexto;
end;

function FormatarCelula(Tipo: TTipoColuna; const Celula: TCelula): string;
begin
  case Tipo of
    tcDinheiro: Result := FormatFloat('"R$ "#,##0.00;"-R$ "#,##0.00', Celula.Numero);
    tcNumero: Result := FormatFloat('#,##0.##', Celula.Numero);
    tcPercentual:
      if Celula.Texto = '' then
        Result := ''
      else
        Result := FormatFloat('0.0', Celula.Numero) + '%';
    tcData:
      if Length(Celula.Texto) = 10 then
        Result := Copy(Celula.Texto, 9, 2) + '/' + Copy(Celula.Texto, 6, 2) + '/' + Copy(Celula.Texto, 1, 4)
      else
        Result := Celula.Texto;
  else
    Result := Celula.Texto;
    // mes no formato aaaa-mm vira mm/aaaa
    if (Length(Result) = 7) and (Result[5] = '-') then
      Result := Copy(Result, 6, 2) + '/' + Copy(Result, 1, 4);
  end;
end;

procedure NovoResumo(var Dados: TDadosRelatorio; const Valor, Legenda: string; Alerta: Boolean = False);
var
  n: Integer;
begin
  n := Length(Dados.Resumos);
  SetLength(Dados.Resumos, n + 1);
  Dados.Resumos[n].Valor := Valor;
  Dados.Resumos[n].Legenda := Legenda;
  Dados.Resumos[n].Alerta := Alerta;
end;

procedure DefinirColunas(var Dados: TDadosRelatorio; const Nomes: array of string);
var
  i: Integer;
begin
  SetLength(Dados.Colunas, Length(Nomes));
  SetLength(Dados.Tipos, Length(Nomes));
  SetLength(Dados.Totalizar, Length(Nomes));
  for i := 0 to High(Nomes) do
  begin
    Dados.Colunas[i] := Nomes[i];
    Dados.Tipos[i] := TipoDaColuna(Nomes[i]);
    Dados.Totalizar[i] := False;
  end;
end;

function ValorEmTexto(const Texto: string): Double;
var
  s: string;
begin
  s := StringReplace(Trim(Texto), 'R$', '', []);
  s := StringReplace(s, '.', '', [rfReplaceAll]);
  Result := StrToFloatDef(Trim(s), 0);
end;

// A conferencia aproveita o relatorio antigo (uRelVendas) e so apresenta o resultado.
procedure MontarConferencia(var Dados: TDadosRelatorio);
var
  Saida, Partes: TStringList;
  i, n, Divergentes: Integer;
  Gravado, Recalculado, Soma, Diferenca: Double;
begin
  DefinirColunas(Dados, ['Pedido', 'Cliente', 'Gravado', 'Recalculado', 'Diferenca']);
  Dados.Tipos[2] := tcDinheiro;
  Dados.Tipos[3] := tcDinheiro;
  Dados.Tipos[4] := tcDinheiro;
  Dados.Totalizar[2] := True;
  Dados.Totalizar[3] := True;
  Dados.Totalizar[4] := True;
  Divergentes := 0;
  Soma := 0;
  Saida := TStringList.Create;
  Partes := TStringList.Create;
  try
    RelatorioVendas(Saida);
    Partes.Delimiter := '|';
    Partes.StrictDelimiter := True;
    for i := 0 to Saida.Count - 1 do
    begin
      Partes.DelimitedText := Saida[i];
      if (Partes.Count <> 4) or (StrToIntDef(Trim(Partes[0]), -1) < 0) then
        Continue;
      Gravado := ValorEmTexto(Partes[2]);
      Recalculado := ValorEmTexto(Partes[3]);
      Diferenca := Recalculado - Gravado;
      n := Length(Dados.Linhas);
      SetLength(Dados.Linhas, n + 1);
      SetLength(Dados.Linhas[n], 5);
      SetLength(Dados.Destacar, n + 1);
      Dados.Linhas[n][0].Texto := Trim(Partes[0]);
      Dados.Linhas[n][1].Texto := Trim(Partes[1]);
      Dados.Linhas[n][2].Numero := Gravado;
      Dados.Linhas[n][3].Numero := Recalculado;
      Dados.Linhas[n][4].Numero := Diferenca;
      Dados.Destacar[n] := Abs(Diferenca) > 0.001;
      if Dados.Destacar[n] then
      begin
        Inc(Divergentes);
        Soma := Soma + Abs(Diferenca);
      end;
    end;
  finally
    Partes.Free;
    Saida.Free;
  end;
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'pedidos conferidos');
  NovoResumo(Dados, IntToStr(Divergentes), 'com total divergente', Divergentes > 0);
  NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', Soma), 'somando as diferenças', Soma > 0);
end;

function LegendaDoTotal(const Coluna: string): string;
begin
  if Coluna = 'Total' then Result := 'total geral'
  else if Coluna = 'Total de frete' then Result := 'total de frete'
  else if Coluna = 'Subtotal' then Result := 'subtotal dos pedidos'
  else if Coluna = 'Desconto' then Result := 'em descontos'
  else if Coluna = 'Comissao' then Result := 'em comissões'
  else if Coluna = 'Saidas' then Result := 'a pagar'
  else if Coluna = 'Entradas' then Result := 'a receber'
  else if Coluna = 'Custo' then Result := 'valor a custo'
  else if Coluna = 'Valor' then Result := 'valor total'
  else if Coluna = 'Receita' then Result := 'receita total'
  else if Coluna = 'Em aberto' then Result := 'em aberto'
  else if Coluna = 'Disponivel' then Result := 'crédito disponível'
  else if Coluna = 'Limite' then Result := 'em limites de crédito'
  else Result := 'em ' + LowerCase(Coluna);
end;

procedure MontarPorSQL(Indice: Integer; var Dados: TDadosRelatorio);
var
  q: TSQLQuery;
  i, n, c: Integer;
  Nomes: array of string;
  Soma: Double;
  Somar: string;
begin
  q := Consultar(SQLRelatorio(Indice));
  try
    SetLength(Nomes, q.FieldCount);
    for i := 0 to q.FieldCount - 1 do
      Nomes[i] := q.Fields[i].FieldName;
    DefinirColunas(Dados, Nomes);
    while not q.EOF do
    begin
      n := Length(Dados.Linhas);
      SetLength(Dados.Linhas, n + 1);
      SetLength(Dados.Linhas[n], q.FieldCount);
      SetLength(Dados.Destacar, n + 1);
      for i := 0 to q.FieldCount - 1 do
      begin
        Dados.Linhas[n][i].Texto := q.Fields[i].AsString;
        if (Dados.Tipos[i] in [tcNumero, tcDinheiro, tcPercentual]) and not q.Fields[i].IsNull then
          Dados.Linhas[n][i].Numero := q.Fields[i].AsFloat;
        if Dados.Colunas[i] = 'Usado %' then
          Dados.Destacar[n] := Dados.Linhas[n][i].Numero > 80;
      end;
      q.Next;
    end;
  finally
    q.Free;
  end;

  Somar := ',' + DEFINICOES[Indice].Somar + ',';
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'registros');
  for c := 0 to High(Dados.Colunas) do
  begin
    Dados.Totalizar[c] := Pos(',' + Dados.Colunas[c] + ',', Somar) > 0;
    if Dados.Colunas[c] = DEFINICOES[Indice].Rotulo then
      Dados.ColunaRotulo := c;
    if Dados.Colunas[c] = DEFINICOES[Indice].Grafico then
      Dados.ColunaGrafico := c;
    if Dados.Totalizar[c] and (Dados.Tipos[c] = tcDinheiro) and (Length(Dados.Resumos) < 4) then
    begin
      Soma := 0;
      for i := 0 to High(Dados.Linhas) do
        Soma := Soma + Dados.Linhas[i][c].Numero;
      NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', Soma), LegendaDoTotal(Dados.Colunas[c]));
    end;
  end;
  if Dados.ColunaRotulo < 0 then
    Dados.ColunaGrafico := -1;
  if Dados.ColunaGrafico >= 0 then
    Dados.TituloGrafico := Dados.Colunas[Dados.ColunaGrafico] + ' por ' + LowerCase(Dados.Colunas[Dados.ColunaRotulo]);
end;

procedure MontarRelatorio(Indice: Integer; out Dados: TDadosRelatorio);
begin
  Dados := Default(TDadosRelatorio);
  Dados.Titulo := DEFINICOES[Indice].Nome;
  Dados.Descricao := DEFINICOES[Indice].Descricao;
  Dados.ColunaRotulo := -1;
  Dados.ColunaGrafico := -1;
  if Indice = 0 then
    MontarConferencia(Dados)
  else
    MontarPorSQL(Indice, Dados);
end;

end.
