unit uRelMontagem;

{$mode delphi}{$H+}

// Monta os dados de um relatorio (colunas, linhas, resumos) a partir de uma consulta ou da conferencia de vendas.

interface

uses
  SysUtils, Classes, SQLDB, uRelCatalogo;

procedure MontarConferencia(var Dados: TDadosRelatorio);
procedure MontarPorSQL(const SQL, Somar, Rotulo, Grafico: string; var Dados: TDadosRelatorio);

implementation

uses
  uConexao, uRelVendas;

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

procedure ConfigurarConferencia(var Dados: TDadosRelatorio);
begin
  DefinirColunas(Dados, ['Pedido', 'Cliente', 'Gravado', 'Recalculado', 'Diferenca']);
  Dados.Tipos[2] := tcDinheiro;
  Dados.Tipos[3] := tcDinheiro;
  Dados.Tipos[4] := tcDinheiro;
  Dados.Totalizar[2] := True;
  Dados.Totalizar[3] := True;
  Dados.Totalizar[4] := True;
end;

procedure AdicionarConferencia(var Dados: TDadosRelatorio; Partes: TStrings; var Divergentes: Integer;
  var Soma: Double);
var
  n: Integer;
  Gravado, Recalculado, Diferenca: Double;
begin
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

procedure LerConferencia(var Dados: TDadosRelatorio; var Divergentes: Integer; var Soma: Double);
var
  Saida, Partes: TStringList;
  i: Integer;
begin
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
      AdicionarConferencia(Dados, Partes, Divergentes, Soma);
    end;
  finally
    Partes.Free;
    Saida.Free;
  end;
end;

// A conferencia aproveita o relatorio antigo (uRelVendas) e so apresenta o resultado.
procedure MontarConferencia(var Dados: TDadosRelatorio);
var
  Divergentes: Integer;
  Soma: Double;
begin
  ConfigurarConferencia(Dados);
  Divergentes := 0;
  Soma := 0;
  LerConferencia(Dados, Divergentes, Soma);
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'pedidos conferidos');
  NovoResumo(Dados, IntToStr(Divergentes), 'com total divergente', Divergentes > 0);
  NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', Soma), 'somando as diferenças', Soma > 0);
end;

function LegendaDoTotal(const Coluna: string): string;
begin
  if Coluna = 'Total' then Result := 'total geral'
  else if Coluna = 'Comissao' then Result := 'em comissões'
  else if Coluna = 'Saidas' then Result := 'a pagar'
  else if Coluna = 'Entradas' then Result := 'a receber'
  else if Coluna = 'Custo' then Result := 'valor a custo'
  else if Coluna = 'Valor' then Result := 'valor total'
  else if Coluna = 'Receita' then Result := 'receita total'
  else if Coluna = 'Limite' then Result := 'em limites de crédito'
  else Result := 'em ' + LowerCase(Coluna);
end;

procedure LerLinha(q: TSQLQuery; var Dados: TDadosRelatorio);
var
  i, n: Integer;
begin
  n := Length(Dados.Linhas);
  SetLength(Dados.Linhas, n + 1);
  SetLength(Dados.Linhas[n], q.FieldCount);
  SetLength(Dados.Destacar, n + 1);
  for i := 0 to q.FieldCount - 1 do
  begin
    Dados.Linhas[n][i].Texto := q.Fields[i].AsString;
    if Dados.Tipos[i] in [tcNumero, tcDinheiro, tcPercentual] then
      Dados.Linhas[n][i].Numero := q.Fields[i].AsFloat;
  end;
end;

procedure LerConsulta(const SQL: string; var Dados: TDadosRelatorio);
var
  q: TSQLQuery;
  i: Integer;
  Nomes: array of string;
begin
  q := Consultar(SQL);
  try
    SetLength(Nomes, q.FieldCount);
    for i := 0 to q.FieldCount - 1 do
      Nomes[i] := q.Fields[i].FieldName;
    DefinirColunas(Dados, Nomes);
    while not q.EOF do
    begin
      LerLinha(q, Dados);
      q.Next;
    end;
  finally
    q.Free;
  end;
end;

procedure ResumirTotal(var Dados: TDadosRelatorio; Coluna: Integer);
var
  i: Integer;
  Soma: Double;
begin
  Soma := 0;
  for i := 0 to High(Dados.Linhas) do
    Soma := Soma + Dados.Linhas[i][Coluna].Numero;
  NovoResumo(Dados, 'R$ ' + FormatFloat('#,##0.00', Soma), LegendaDoTotal(Dados.Colunas[Coluna]));
end;

procedure ClassificarColuna(var Dados: TDadosRelatorio; c: Integer; const Lista, Rotulo, Grafico: string);
begin
  Dados.Totalizar[c] := Pos(',' + Dados.Colunas[c] + ',', Lista) > 0;
  if Dados.Colunas[c] = Rotulo then
    Dados.ColunaRotulo := c;
  if Dados.Colunas[c] = Grafico then
    Dados.ColunaGrafico := c;
  if Dados.Totalizar[c] and (Dados.Tipos[c] = tcDinheiro) and (Length(Dados.Resumos) < 4) then
    ResumirTotal(Dados, c);
end;

procedure MontarPorSQL(const SQL, Somar, Rotulo, Grafico: string; var Dados: TDadosRelatorio);
var
  c: Integer;
begin
  LerConsulta(SQL, Dados);
  NovoResumo(Dados, IntToStr(Length(Dados.Linhas)), 'registros');
  for c := 0 to High(Dados.Colunas) do
    ClassificarColuna(Dados, c, ',' + Somar + ',', Rotulo, Grafico);
  if Dados.ColunaRotulo < 0 then
    Dados.ColunaGrafico := -1;
  if Dados.ColunaGrafico >= 0 then
    Dados.TituloGrafico := Dados.Colunas[Dados.ColunaGrafico] + ' por ' + LowerCase(Dados.Colunas[Dados.ColunaRotulo]);
end;

end.
