unit uGraficoPainel;

{$mode delphi}{$H+}

// Desenho do grafico dos ultimos pedidos e do veu dos modais (apoio de uFrmPrincipal).

interface

uses
  SysUtils, Classes, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Grids;

procedure DesenharGraficoPedidos(PB: TPaintBox);
// abre Janela em modal por cima de um veu escuro sobre Dono (cria o veu na primeira vez)
procedure AbrirModalComVeu(Dono: TForm; var Veu: TForm; Janela: TForm);

type
  TAreasPainel = record
    Painel, Repor, Grafico, Ultimos: TPanel;
    PB: TPaintBox;
    GrdRepor, GrdUltimos: TStringGrid;
    Cartoes: array[0..3] of TPanel;
  end;
  TCartoes = record
    Vendas, Receber, Pagar, Estoque: TLabel;
    VendasNota, ReceberNota, PagarNota, EstoqueNota: TLabel;
    GrdRepor, GrdUltimos: TStringGrid;
  end;

// distribui cartoes, grafico e tabelas conforme o tamanho do painel
procedure PosicionarPainel(const A: TAreasPainel);
// preenche os cartoes e as tabelas do painel inicial
procedure AtualizarCartoes(const C: TCartoes);

implementation

uses
  Types, SQLDB, uConexao, uFormatacao, uPainel;

const
  MAX_BARRAS = 12;

type
  TBarras = record
    N: Integer;
    Maximo: Double;
    Valores: array[0..MAX_BARRAS - 1] of Double;
    Nomes: array[0..MAX_BARRAS - 1] of string;
  end;

procedure CarregarBarras(var B: TBarras);
var q: TSQLQuery;
begin
  B.N := 0;
  B.Maximo := 1;
  q := Consultar('select id, total from (select id, total from pedidos order by id desc limit 12) order by id');
  try
    while not q.EOF do
    begin
      B.Nomes[B.N] := 'Pedido ' + q.Fields[0].AsString;
      B.Valores[B.N] := q.Fields[1].AsFloat;
      if B.Valores[B.N] > B.Maximo then B.Maximo := B.Valores[B.N];
      Inc(B.N);
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

procedure DesenharBarra(C: TCanvas; X, Base, Larg, H: Integer; Ultima: Boolean; V: Double; const Nome: string);
var s: string;
begin
  with C do
  begin
    Pen.Style := psClear;
    Brush.Style := bsSolid;
    if Ultima then Brush.Color := $001CA6EA else Brush.Color := $00534012;
    Rectangle(X, Base - H, X + Larg, Base);
    Pen.Style := psSolid;
    Brush.Style := bsClear;
    Font.Color := $002C261B;
    s := FormatFloat('#,##0', V);
    TextOut(X + (Larg - TextWidth(s)) div 2, Base - H - 18, s);
    Font.Color := $007D7566;
    TextOut(X + (Larg - TextWidth(Nome)) div 2, Base + 5, Nome);
  end;
end;

procedure DesenharGraficoPedidos(PB: TPaintBox);
var
  b: TBarras; i, larg, passo, base: Integer;
begin
  CarregarBarras(b);
  if b.N = 0 then Exit;
  PB.Canvas.Font.Height := -12;
  base := PB.Height - 22;
  passo := PB.Width div b.N;
  larg := passo * 6 div 10;
  PB.Canvas.Pen.Color := $00E3E0D9;
  PB.Canvas.Line(0, base, PB.Width, base);
  for i := 0 to b.N - 1 do
    DesenharBarra(PB.Canvas, i * passo + (passo - larg) div 2, base, larg,
      Round((base - 24) * b.Valores[i] / b.Maximo), i = b.N - 1, b.Valores[i], b.Nomes[i]);
end;

function CriarVeu(Dono: TForm): TForm;
begin
  Result := TForm.CreateNew(Dono);
  Result.BorderStyle := bsNone;
  Result.Color := clBlack;
  Result.AlphaBlend := True;
  Result.AlphaBlendValue := 120;
  Result.PopupMode := pmExplicit;
  Result.PopupParent := Dono;
end;

procedure AbrirModalComVeu(Dono: TForm; var Veu: TForm; Janela: TForm);
var canto: TPoint;
begin
  if Veu = nil then
    Veu := CriarVeu(Dono);
  canto := Dono.ClientToScreen(Point(0, 0));
  Veu.SetBounds(canto.X, canto.Y, Dono.ClientWidth, Dono.ClientHeight);
  Veu.Show;
  try
    Janela.PopupMode := pmExplicit;
    Janela.PopupParent := Veu;
    Janela.ShowModal;
  finally
    Veu.Hide;
  end;
end;

procedure PosicionarPainel(const A: TAreasPainel);
var larg, alt, w, i, meio: Integer;
begin
  larg := A.Painel.ClientWidth;
  alt := A.Painel.ClientHeight;
  w := (larg - 24 * 2 - 16 * 3) div 4;
  for i := 0 to 3 do
    A.Cartoes[i].SetBounds(24 + i * (w + 16), 24, w, 116);
  meio := (alt - 24 - 116 - 16 - 16 - 24) div 2;
  A.Repor.SetBounds(larg - 24 - 420, 156, 420, meio);
  A.Grafico.SetBounds(24, 156, larg - 24 * 2 - 420 - 16, meio);
  A.Ultimos.SetBounds(24, 156 + meio + 16, larg - 48, meio);
  A.PB.SetBounds(20, 52, A.Grafico.Width - 40, meio - 68);
  A.GrdRepor.SetBounds(20, 52, 380, meio - 68);
  A.GrdUltimos.SetBounds(20, 52, A.Ultimos.Width - 40, meio - 68);
  AjustarColunas(A.GrdRepor);
  AjustarColunas(A.GrdUltimos);
  A.PB.Invalidate;
end;

procedure AtualizarCartoes(const C: TCartoes);
var mes: string; n: Integer;
begin
  mes := FormatDateTime('yyyy"-"mm', Date);
  C.Vendas.Caption := Dinheiro(VendasDoMes(mes));
  C.VendasNota.Caption := 'Pedidos fechados neste mês';
  C.Receber.Caption := Dinheiro(TotalAReceber);
  C.ReceberNota.Caption := 'Títulos em aberto';
  C.Pagar.Caption := Dinheiro(TotalAPagar);
  C.PagarNota.Caption := 'Contas em aberto';
  n := ProdutosAbaixoDoMinimo;
  C.Estoque.Caption := IntToStr(n);
  if n = 1 then C.EstoqueNota.Caption := 'produto precisa de compra'
  else C.EstoqueNota.Caption := 'produtos precisam de compra';
  PreencherGrade(C.GrdRepor, 'select nome as "Produto", estoque as "Saldo", minimo as "Minimo" from produtos where estoque < minimo');
  PreencherGrade(C.GrdUltimos, SQLUltimosPedidos);
end;

end.
