program testes;
// Motor dos testes de caracterização. Os casos ficam em casos.inc.
// Cada caso grava o que o sistema FAZ HOJE; o resultado é comparado com esperado.txt.
{$mode delphi}{$H+}
uses
  cthreads, cwstring, Interfaces, Forms, SysUtils, Classes,
  uConfig, uConexao, uGlobais, uFuncoes, uFrmPedido, uNotaFiscal, uOrcamento, uComissao, uRelVendas, uCliente, uProduto;

var
  Saida: TStringList;
  NumeroCaso: Integer = 0;

// Uma verificação: onde o sistema respondeu, em que caso e o quê.
procedure Foto(const Lugar, Caso, Valor: string);
begin
  Saida.Add(Lugar + ' | ' + Caso + ' :: ' + Valor);
end;

function Dinheiro(const SQL: string): string;
begin
  Result := FormatFloat('0.00', StrToFloatDef(Valor(SQL), 0));
end;

// Fecha um pedido pela tela e fotografa tudo o que depende dele.
// Itens em pares: [produto, quantidade, produto, quantidade...]
procedure Pedido(const Caso: string; ClienteId: Integer; const Itens: array of Integer);
var
  i, p: Integer;
  Linha, Estoque, Id: string;
  Subtotal: Double;
begin
  Inc(NumeroCaso);
  FrmPedido.FormShow(nil);
  for i := 0 to FrmPedido.cboCliente.Items.Count - 1 do
    if PtrInt(FrmPedido.cboCliente.Items.Objects[i]) = ClienteId then
      FrmPedido.cboCliente.ItemIndex := i;
  i := 0;
  while i < High(Itens) do
  begin
    for p := 0 to FrmPedido.cboProduto.Items.Count - 1 do
      if PtrInt(FrmPedido.cboProduto.Items.Objects[p]) = Itens[i] then
        FrmPedido.cboProduto.ItemIndex := p;
    FrmPedido.edtQtd.Text := IntToStr(Itens[i + 1]);
    FrmPedido.btnAddClick(nil);
    Inc(i, 2);
  end;
  Linha := '';
  Subtotal := 0;
  for i := 1 to FrmPedido.grd.RowCount - 1 do
  begin
    Linha := Linha + FrmPedido.grd.Cells[2, i] + ' x ' + FrmPedido.grd.Cells[3, i] + ' = ' + FrmPedido.grd.Cells[4, i] + '; ';
    Subtotal := Subtotal + StrToFloat(FrmPedido.grd.Cells[2, i]) * PrecoProduto(StrToInt(FrmPedido.grd.Cells[0, i]));
  end;
  Foto('itens na tela', Caso, Linha);

  FrmPedido.btnFecharClick(nil);
  Linha := '';
  for i := 1 to FrmPedido.memTotais.Lines.Count - 1 do
    Linha := Linha + Trim(FrmPedido.memTotais.Lines[i]) + ' | ';
  Foto('tela do pedido', Caso, Linha);

  Id := IntToStr(gPedidoAtual);
  Foto('pedido gravado no banco', Caso, 'total ' + Dinheiro('select total from pedidos where id=' + Id));
  Foto('financeiro (título a receber)', Caso, 'valor ' + Dinheiro('select valor from receber where pedido_id=' + Id));
  Estoque := '';
  i := 0;
  while i < High(Itens) do
  begin
    Estoque := Estoque + 'produto ' + IntToStr(Itens[i]) + ': ' + Valor('select estoque from produtos where id=' + IntToStr(Itens[i])) + '; ';
    Inc(i, 2);
  end;
  Foto('estoque', Caso, Estoque);
  Foto('limite de crédito', Caso, 'disponível ' + FormatFloat('0.00', LimiteDisponivel(ClienteId)));

  FrmPedido.btnNotaClick(nil);
  Foto('nota fiscal', Caso, FrmPedido.memTotais.Lines[FrmPedido.memTotais.Lines.Count - 1]);
  Foto('orçamento', Caso, 'total ' + FormatFloat('0.00', TotalOrcamento(ClienteId, Subtotal)));

  FrmPedido.btnLimparClick(nil);
  Foto('botão limpar', Caso, 'itens depois de limpar: ' + IntToStr(FrmPedido.grd.RowCount - 1));
end;

// Relatório de vendas (as N primeiras linhas de pedido) e a comissão do mês.
procedure Conferencia(const Caso: string; Quantos: Integer);
var
  r: TStringList;
  i: Integer;
begin
  r := TStringList.Create;
  RelatorioVendas(r);
  for i := 2 to 1 + Quantos do
    Foto('relatório de vendas', Caso + ', linha ' + IntToStr(i - 1), r[i]);
  r.Free;
  Foto('comissão do vendedor', Caso, FormatFloat('0.00', ComissaoVendedor(FormatDateTime('yyyy-mm', Date))));
end;

function Chave(const Linha: string): string;
begin
  Result := Copy(Linha, 1, Pos(' :: ', Linha) - 1);
end;

function Conteudo(const Linha: string): string;
begin
  Result := Copy(Linha, Pos(' :: ', Linha) + 4, MaxInt);
end;

function Lugar(const Linha: string): string;
begin
  Result := Copy(Linha, 1, Pos(' | ', Linha) - 1);
end;

var
  Atual, Esperado, Era, Resumo, Iguais: string;
  Lista, Lugares: TStringList;
  i, j, k, Falhas, NoLugar, Total: Integer;
begin
  Application.Initialize;
  DeleteFile(PastaDados + 'erp.db');   // banco novo, só dos testes
  Conectar;
  Application.CreateForm(TFrmPedido, FrmPedido);
  Saida := TStringList.Create;
  try
    {$I casos.inc}
  except
    on e: Exception do
    begin
      writeln('ERRO no caso ', NumeroCaso, ': ', e.Message);
      Halt(2);
    end;
  end;
  Atual := ExtractFilePath(ParamStr(0)) + 'atual.txt';
  Esperado := ExtractFilePath(ParamStr(0)) + 'esperado.txt';
  Saida.SaveToFile(Atual);
  Lugares := TStringList.Create;
  for i := 0 to Saida.Count - 1 do
    if Lugares.IndexOf(Lugar(Saida[i])) < 0 then
      Lugares.Add(Lugar(Saida[i]));
  if not FileExists(Esperado) then
  begin
    Saida.SaveToFile(Esperado);
    writeln('Comportamento atual congelado: ', Saida.Count, ' verificações em ', Lugares.Count, ' lugares do sistema:');
    for i := 0 to Lugares.Count - 1 do
      writeln('  ', Lugares[i]);
    Halt(0);
  end;
  Lista := TStringList.Create;
  Lista.LoadFromFile(Esperado);
  Falhas := 0;
  Resumo := '';
  Iguais := '';
  for k := 0 to Lugares.Count - 1 do
  begin
    NoLugar := 0;
    Total := 0;
    for i := 0 to Saida.Count - 1 do
      if Lugar(Saida[i]) = Lugares[k] then
      begin
        Inc(Total);
        Era := '(não existia)';
        for j := 0 to Lista.Count - 1 do
          if Chave(Lista[j]) = Chave(Saida[i]) then
            Era := Conteudo(Lista[j]);
        if Era <> Conteudo(Saida[i]) then
        begin
          Inc(NoLugar);
          if NoLugar = 1 then   // um exemplo por lugar
          begin
            writeln('MUDOU  ', Chave(Saida[i]));
            writeln('  era:   ', Era);
            writeln('  agora: ', Conteudo(Saida[i]));
          end;
        end;
      end;
    Inc(Falhas, NoLugar);
    if NoLugar > 0 then
      Resumo := Resumo + '  ' + Lugares[k] + ': ' + IntToStr(NoLugar) + ' de ' + IntToStr(Total) + LineEnding
    else
    begin
      if Iguais <> '' then Iguais := Iguais + ', ';
      Iguais := Iguais + Lugares[k];
    end;
  end;
  if (Falhas = 0) and (Lista.Count = Saida.Count) then
    writeln('OK: ', Saida.Count, ' verificações iguais ao comportamento congelado')
  else
  begin
    writeln;
    writeln('ONDE O COMPORTAMENTO MUDOU');
    write(Resumo);
    writeln('SEM MUDANÇA: ', Iguais);
    writeln('FALHOU: ', Falhas, ' diferença(s)');
    Halt(1);
  end;
end.
