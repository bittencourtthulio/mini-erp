unit uFuncoes;

{$mode delphi}{$H+}

interface

uses
  SysUtils, SQLDB;

function Formata1(v: Double): string;
function Formata2(v: Double): string;
function Formata3(v: Double): string;
function Formata4(v: Double): string;
function BuscaCliente(Nome: string): Integer;
function NomeCliente(Id: Integer): string;
function PegaUF(Id: Integer): string;
function PegaTipo(Id: Integer): string;
function PrecoProduto(Id: Integer): Double;
function TemEstoque(Id: Integer; Qtd: Double): Boolean;
procedure BaixaEstoque(Id: Integer; Qtd: Double);
function ProximoId(Tabela: string): Integer;
function Aliquota(UF: string): Double;
function LimiteDisponivel(Id: Integer): Double;

implementation

uses
  uConexao, uFormatacao, uCalculoPedido;

function Formata1(v: Double): string;
var
  Texto: string;
begin
  Texto := FormatFloat('0.00', v);
  Texto := StringReplace(Texto, '.', ',', [rfReplaceAll]);
  Result := 'R$ ' + Texto;
end;

function Formata2(v: Double): string;
var
  Texto: string;
begin
  Texto := FormatFloat('0.00', v);
  Texto := StringReplace(Texto, '.', ',', [rfReplaceAll]);
  Result := 'R$' + Texto;
end;

function Formata3(v: Double): string;
var
  Texto: string;
begin
  Texto := FormatFloat('0.00', v);
  Texto := StringReplace(Texto, '.', ',', [rfReplaceAll]);
  Result := '' + Texto;
end;

function Formata4(v: Double): string;
var
  Texto: string;
begin
  Texto := FormatFloat('0.00', v);
  Texto := StringReplace(Texto, '.', ',', [rfReplaceAll]);
  Result := 'BRL ' + Texto;
end;

function BuscaCliente(Nome: string): Integer;
begin
  // busca o código pelo nome (não mexer!)
  Result := StrToIntDef(Valor('select id from clientes where nome like ' + QuotedStr('%' + Nome + '%')), 0);
end;

function NomeCliente(Id: Integer): string;
begin
  Result := Valor('select nome from clientes where id=' + IntToStr(Id));
end;

function PegaUF(Id: Integer): string;
begin
  Result := Valor('select uf from clientes where id=' + IntToStr(Id));
end;

function PegaTipo(Id: Integer): string;
begin
  Result := Valor('select tipo from clientes where id=' + IntToStr(Id));
end;

function PrecoProduto(Id: Integer): Double;
var q: TSQLQuery;
begin
  q := Consultar('select preco from produtos where id=' + IntToStr(Id));
  Result := q.Fields[0].AsFloat;
  q.Free;
end;

function TemEstoque(Id: Integer; Qtd: Double): Boolean;
var q: TSQLQuery;
begin
  q := Consultar('select estoque from produtos where id=' + IntToStr(Id));
  Result := q.Fields[0].AsFloat >= Qtd;
  q.Free;
end;

procedure BaixaEstoque(Id: Integer; Qtd: Double);
begin
  IniciarLote;
  try
    Executar('update produtos set estoque = estoque - ' + NumeroSQL(Qtd) + ' where id=' + IntToStr(Id));
    Executar('insert into movimentos(produto_id,data,qtd,tipo) values(' + IntToStr(Id) + ',''' +
      DataSQL(Date) + ''',' + NumeroSQL(Qtd) + ',''S'')');
    ConfirmarLote;
  except
    DesfazerLote;
    raise;
  end;
end;

function ProximoId(Tabela: string): Integer;
begin
  Result := StrToIntDef(Valor('select max(id) from ' + Tabela), 0) + 1;
end;

function Aliquota(UF: string): Double;
begin
  Result := AliquotaUF(UF);
end;

function LimiteDisponivel(Id: Integer): Double;
var q: TSQLQuery; lim, aberto: Double;
begin
  q := Consultar('select limite from clientes where id=' + IntToStr(Id));
  lim := q.Fields[0].AsFloat;
  q.Free;
  q := Consultar('select coalesce(sum(r.valor),0) from receber r, pedidos p where r.pedido_id=p.id and r.pago=0 and p.cliente_id=' + IntToStr(Id));
  aberto := q.Fields[0].AsFloat;
  q.Free;
  Result := lim - aberto;
end;

end.
