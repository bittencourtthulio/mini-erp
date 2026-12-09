unit uRelTabela;

{$mode delphi}{$H+}

// Desenha a tabela do relatorio: cabecalho, linhas e totais.

interface

uses
  SysUtils, Graphics, uRelCatalogo;

procedure DesenharTabela(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio);

implementation

uses
  uRelDesenhoBase;

type
  TMedidas = record
    Esquerda, Direita: array of Integer;
  end;

procedure CalcularMedidas(Largura: Integer; const Dados: TDadosRelatorio; var M: TMedidas);
var
  c, Soma, X: Integer;
begin
  SetLength(M.Esquerda, Length(Dados.Colunas));
  SetLength(M.Direita, Length(Dados.Colunas));
  Soma := 0;
  for c := 0 to High(Dados.Colunas) do
    Inc(Soma, Peso(Dados.Colunas[c]));
  X := MARGEM;
  for c := 0 to High(Dados.Colunas) do
  begin
    M.Esquerda[c] := X;
    Inc(X, (Largura - 2 * MARGEM) * Peso(Dados.Colunas[c]) div Soma);
    M.Direita[c] := X;
  end;
end;

procedure Celula(Canvas: TCanvas; const Dados: TDadosRelatorio; const M: TMedidas; Coluna, Topo: Integer;
  const S: string; CorTexto: TColor; Negrito: Boolean);
begin
  if ADireita(Dados.Tipos[Coluna]) then
    Escrever(Canvas, M.Direita[Coluna] - 8, Topo + 8, S, 13, CorTexto, Negrito, True)
  else
    Escrever(Canvas, M.Esquerda[Coluna] + 8, Topo + 8, S, 13, CorTexto, Negrito);
end;

procedure CelulaClasse(Canvas: TCanvas; X, Y: Integer; const Texto: string);
begin
  if Texto = 'A' then
    Caixa(Canvas, X + 6, Y + 5, X + 32, Y + 25, AMBAR)
  else if Texto = 'B' then
    Caixa(Canvas, X + 6, Y + 5, X + 32, Y + 25, LINHA)
  else
    Caixa(Canvas, X + 6, Y + 5, X + 32, Y + 25, FUNDO);
  Escrever(Canvas, X + 14, Y + 8, Texto, 13, TINTA, True);
end;

procedure DesenharLinha(Canvas: TCanvas; Y, Largura, i: Integer; const Dados: TDadosRelatorio; const M: TMedidas);
var
  c: Integer;
  Cor: TColor;
  Texto: string;
begin
  if Dados.Destacar[i] then
    Caixa(Canvas, MARGEM, Y, Largura - MARGEM, Y + ALT_LINHA, ROSA);
  for c := 0 to High(Dados.Colunas) do
  begin
    Texto := FormatarCelula(Dados.Tipos[c], Dados.Linhas[i][c]);
    Cor := TINTA;
    if Dados.Destacar[i] and (Dados.Colunas[c] = 'Diferenca') then
      Cor := VERMELHO;
    if Dados.Tipos[c] = tcClasse then
      CelulaClasse(Canvas, M.Esquerda[c], Y, Texto)
    else
      Celula(Canvas, Dados, M, c, Y, Texto, Cor, Cor = VERMELHO);
  end;
end;

procedure DesenharTotais(Canvas: TCanvas; Y: Integer; const Dados: TDadosRelatorio; const M: TMedidas);
var
  c, i: Integer;
  Total: TCelula;
  Alguma: Boolean;
begin
  Alguma := False;
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
      Alguma := True;
  if not Alguma then
    Exit;
  for c := 0 to High(Dados.Colunas) do
    if Dados.Totalizar[c] then
    begin
      Total.Numero := 0;
      for i := 0 to High(Dados.Linhas) do
        Total.Numero := Total.Numero + Dados.Linhas[i][c].Numero;
      Celula(Canvas, Dados, M, c, Y + 2, FormatarCelula(Dados.Tipos[c], Total), TINTA, True);
    end;
  if not Dados.Totalizar[0] then
    Escrever(Canvas, MARGEM + 8, Y + 10, 'Total', 13, TINTA, True);
end;

procedure DesenharTabela(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio);
var
  c, i: Integer;
  M: TMedidas;
begin
  CalcularMedidas(Largura, Dados, M);
  for c := 0 to High(Dados.Colunas) do
    Celula(Canvas, Dados, M, c, Y, Titulo(Dados.Colunas[c]), CINZA, True);
  Inc(Y, ALT_LINHA);
  Caixa(Canvas, MARGEM, Y - 2, Largura - MARGEM, Y, TINTA);
  if Length(Dados.Linhas) = 0 then
  begin
    Escrever(Canvas, MARGEM + 8, Y + 10, 'Nada a mostrar neste relatório.', 14, CINZA);
    Exit;
  end;
  for i := 0 to High(Dados.Linhas) do
  begin
    DesenharLinha(Canvas, Y, Largura, i, Dados, M);
    Inc(Y, ALT_LINHA);
    Caixa(Canvas, MARGEM, Y - 1, Largura - MARGEM, Y, LINHA);
  end;
  Caixa(Canvas, MARGEM, Y - 1, Largura - MARGEM, Y + 1, TINTA);
  DesenharTotais(Canvas, Y, Dados, M);
end;

end.
