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
function TipoDaColuna(const Nome: string): TTipoColuna;

implementation

uses
  uRelDefinicoes, uRelMontagem;

function QuantidadeRelatorios: Integer;
begin
  Result := DefQuantidade;
end;

function NomeRelatorio(Indice: Integer): string;
begin
  Result := DefNome(Indice);
end;

function GrupoRelatorio(Indice: Integer): string;
begin
  Result := DefGrupo(Indice);
end;

function SQLRelatorio(Indice: Integer): string;
begin
  Result := DefSQL(Indice);
end;

function TipoDaColuna(const Nome: string): TTipoColuna;
const
  DINHEIRO = ',Total,Receita,Custo,Valor,Preco,Comissao,Limite,Ticket medio,Taxa paga,Entradas,Saidas,';
  NUMERO = ',Qtd,Pedidos,Compras,Ocorrencias,Estoque,Saldo,Minimo,Comprar,';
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
    tcPercentual: Result := FormatFloat('0.0', Celula.Numero) + '%';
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

procedure MontarRelatorio(Indice: Integer; out Dados: TDadosRelatorio);
begin
  Dados := Default(TDadosRelatorio);
  Dados.Titulo := DefNome(Indice);
  Dados.Descricao := DefDescricao(Indice);
  Dados.ColunaRotulo := -1;
  Dados.ColunaGrafico := -1;
  if Indice = 0 then
    MontarConferencia(Dados)
  else
    MontarPorSQL(DefSQL(Indice), DefSomar(Indice), DefRotulo(Indice), DefGrafico(Indice), Dados);
end;

end.
