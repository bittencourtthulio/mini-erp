unit uRelDesenho;

{$mode delphi}{$H+}

// Desenha a folha do relatorio: cabecalho, resumo, grafico e tabela.

interface

uses
  SysUtils, Math, Graphics, uRelCatalogo;

function AlturaFolha(const Dados: TDadosRelatorio): Integer;
procedure DesenharFolha(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);

implementation

uses
  uRelDesenhoBase, uRelTabela;

function AlturaFolha(const Dados: TDadosRelatorio): Integer;
begin
  Result := ALT_CABECALHO + ALT_RESUMO + AlturaGrafico(Dados) + 36 + (Length(Dados.Linhas) + 1) * ALT_LINHA + 40;
end;

procedure DesenharBarra(Canvas: TCanvas; Largura, YBarra, X0, X1, i: Integer; Maior: Double;
  const Dados: TDadosRelatorio);
var
  V: Double;
  W: Integer;
begin
  V := Dados.Linhas[i][Dados.ColunaGrafico].Numero;
  W := Max(2, Round((X1 - X0) * Max(V, 0) / Maior));
  Escrever(Canvas, MARGEM, YBarra + 3, Copy(FormatarCelula(Dados.Tipos[Dados.ColunaRotulo],
    Dados.Linhas[i][Dados.ColunaRotulo]), 1, 30), 13, TINTA);
  Caixa(Canvas, X0, YBarra + 2, X1, YBarra + 20, FUNDO);
  if SameValue(V, Maior) then
    Caixa(Canvas, X0, YBarra + 2, X0 + W, YBarra + 20, AMBAR)
  else
    Caixa(Canvas, X0, YBarra + 2, X0 + W, YBarra + 20, PETROLEO);
  Escrever(Canvas, Largura - MARGEM, YBarra + 3, FormatarCelula(Dados.Tipos[Dados.ColunaGrafico],
    Dados.Linhas[i][Dados.ColunaGrafico]), 13, TINTA, True, True);
end;

function MaiorBarra(n: Integer; const Dados: TDadosRelatorio): Double;
var
  i: Integer;
begin
  Result := 0.01;
  for i := 0 to n - 1 do
    Result := Max(Result, Dados.Linhas[i][Dados.ColunaGrafico].Numero);
end;

function DesenharGrafico(Canvas: TCanvas; Y, Largura: Integer; const Dados: TDadosRelatorio): Integer;
var
  i, n: Integer;
  Maior: Double;
  Texto: string;
begin
  Result := Y;
  n := Barras(Dados);
  if n = 0 then
    Exit;
  Texto := Titulo(Dados.Colunas[Dados.ColunaGrafico]);
  if n < Length(Dados.Linhas) then
    Texto := Texto + ' (' + IntToStr(n) + ' primeiros)';
  Escrever(Canvas, MARGEM, Y, Texto, 15, TINTA, True);
  Maior := MaiorBarra(n, Dados);
  for i := 0 to n - 1 do
    DesenharBarra(Canvas, Largura, Y + 36 + i * ALT_BARRA, MARGEM + 230, Largura - MARGEM - 130, i, Maior, Dados);
  Result := Y + AlturaGrafico(Dados);
end;

procedure DesenharCabecalho(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);
begin
  Caixa(Canvas, 0, 0, Largura, 6, PETROLEO);
  Escrever(Canvas, MARGEM, 26, Dados.Titulo, 26, TINTA, True);
  Escrever(Canvas, MARGEM, 60, Dados.Descricao, 13, CINZA);
  Escrever(Canvas, Largura - MARGEM, 30, 'Comercial Serrana', 14, TINTA, True, True);
  Escrever(Canvas, Largura - MARGEM, 52, 'Emitido em ' + FormatDateTime('dd/mm/yyyy hh:nn', Now), 12, CINZA, False, True);
  Caixa(Canvas, MARGEM, ALT_CABECALHO - 1, Largura - MARGEM, ALT_CABECALHO, LINHA);
end;

procedure DesenharResumos(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);
var
  i, X, Passo: Integer;
  Cor: TColor;
begin
  Passo := (Largura - 2 * MARGEM) div Max(3, Length(Dados.Resumos));
  for i := 0 to High(Dados.Resumos) do
  begin
    X := MARGEM + i * Passo;
    if i > 0 then
      Caixa(Canvas, X - 18, ALT_CABECALHO + 18, X - 17, ALT_CABECALHO + 68, LINHA);
    if Dados.Resumos[i].Alerta then
      Cor := VERMELHO
    else
      Cor := TINTA;
    Escrever(Canvas, X, ALT_CABECALHO + 16, Dados.Resumos[i].Valor, 26, Cor, True);
    Escrever(Canvas, X, ALT_CABECALHO + 52, Dados.Resumos[i].Legenda, 12, CINZA);
  end;
end;

procedure DesenharFolha(Canvas: TCanvas; Largura: Integer; const Dados: TDadosRelatorio);
var
  Y: Integer;
begin
  Caixa(Canvas, 0, 0, Largura, AlturaFolha(Dados), clWhite);
  DesenharCabecalho(Canvas, Largura, Dados);
  if Length(Dados.Resumos) > 0 then
    DesenharResumos(Canvas, Largura, Dados);
  Y := ALT_CABECALHO + ALT_RESUMO;
  Y := DesenharGrafico(Canvas, Y, Largura, Dados);
  DesenharTabela(Canvas, Y + 8, Largura, Dados);
end;

end.
