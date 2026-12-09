unit uRelDesenhoBase;

{$mode delphi}{$H+}

// Cores, medidas e primitivas de desenho da folha do relatorio.

interface

uses
  SysUtils, Math, Graphics, uRelCatalogo;

const
  PETROLEO = $003B3012;
  TINTA = $002C261B;
  CINZA = $007D7566;
  LINHA = $00E3E0D9;
  FUNDO = $00F7F5F4;
  AMBAR = $001CA6EA;
  VERMELHO = $002F40B3;
  ROSA = $00ECEFFD;

  MARGEM = 36;
  ALT_CABECALHO = 92;
  ALT_RESUMO = 92;
  ALT_BARRA = 28;
  ALT_LINHA = 30;
  MAX_BARRAS = 8;

function Barras(const Dados: TDadosRelatorio): Integer;
function AlturaGrafico(const Dados: TDadosRelatorio): Integer;
procedure Escrever(Canvas: TCanvas; X, Y: Integer; const Texto: string; Tamanho: Integer; Cor: TColor;
  Negrito: Boolean = False; ADireita: Boolean = False);
procedure Caixa(Canvas: TCanvas; X1, Y1, X2, Y2: Integer; Cor: TColor);
function Titulo(const Coluna: string): string;
function ADireita(Tipo: TTipoColuna): Boolean;
function Peso(const Coluna: string): Integer;

implementation

function Barras(const Dados: TDadosRelatorio): Integer;
begin
  if (Dados.ColunaGrafico < 0) or (Length(Dados.Linhas) = 0) then
    Result := 0
  else
    Result := Min(Length(Dados.Linhas), MAX_BARRAS);
end;

function AlturaGrafico(const Dados: TDadosRelatorio): Integer;
begin
  if Barras(Dados) = 0 then
    Result := 0
  else
    Result := 40 + Barras(Dados) * ALT_BARRA + 28;
end;

procedure Escrever(Canvas: TCanvas; X, Y: Integer; const Texto: string; Tamanho: Integer; Cor: TColor;
  Negrito: Boolean = False; ADireita: Boolean = False);
begin
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Height := -Tamanho;
  Canvas.Font.Color := Cor;
  if Negrito then
    Canvas.Font.Style := [fsBold]
  else
    Canvas.Font.Style := [];
  if ADireita then
    Dec(X, Canvas.TextWidth(Texto));
  Canvas.TextOut(X, Y, Texto);
end;

procedure Caixa(Canvas: TCanvas; X1, Y1, X2, Y2: Integer; Cor: TColor);
begin
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Cor;
  Canvas.FillRect(X1, Y1, X2, Y2);
end;

function Titulo(const Coluna: string): string;
const
  DE: array[0..8] of string = ('Cod', 'Preco', 'Mes', 'Comissao', 'Ocorrencias', 'Ticket medio', 'Minimo', 'Saidas', 'Diferenca');
  PARA: array[0..8] of string = ('Código', 'Preço', 'Mês', 'Comissão', 'Ocorrências', 'Ticket médio', 'Mínimo', 'Saídas', 'Diferença');
var
  i: Integer;
begin
  Result := Coluna;
  for i := 0 to High(DE) do
    if Coluna = DE[i] then
      Result := PARA[i];
end;

function ADireita(Tipo: TTipoColuna): Boolean;
begin
  Result := Tipo in [tcNumero, tcDinheiro, tcPercentual];
end;

// largura relativa de cada coluna
function Peso(const Coluna: string): Integer;
begin
  if (Coluna = 'Cliente') or (Coluna = 'Nome') or (Coluna = 'Produto') or (Coluna = 'Fornecedor') then
    Result := 8
  else if (Coluna = 'CNPJ') then
    Result := 5
  else if (Coluna = 'UF') or (Coluna = 'Tipo') or (Coluna = 'Cod') or (Coluna = 'Pedido') or (Coluna = 'Classe') then
    Result := 2
  else
    Result := 4;
end;

end.
