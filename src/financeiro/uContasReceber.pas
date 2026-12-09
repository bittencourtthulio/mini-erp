unit uContasReceber;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
procedure BaixarTitulo(Id: Integer); overload;
procedure BaixarTitulo(Id: Integer; ValorPago: Double); overload;
function SQLReceber: string;

implementation

uses
  uConexao, uFormatacao;

procedure GerarTitulo(PedidoId: Integer; Valor: Double);
begin
  // vencimento em 30 dias (mês comercial)
  Executar('insert into receber(pedido_id,vencimento,valor,pago) values(' + IntToStr(PedidoId) + ',''' +
    DataSQL(Date + 30) + ''',' + NumeroSQL(Valor) + ',0)');
end;

procedure BaixarTitulo(Id: Integer); overload;
begin
  Executar('update receber set pago=1 where id=' + IntToStr(Id));
end;

procedure BaixarTitulo(Id: Integer; ValorPago: Double); overload;
var
  Aberto: Double;
begin
  if ValorPago <= 0 then
    raise Exception.Create('Valor pago deve ser maior que zero');
  Aberto := StrToFloatDef(Valor('select valor from receber where pago=0 and id=' + IntToStr(Id)), -1);
  if Aberto < 0 then
    raise Exception.Create('Titulo inexistente ou ja baixado');
  if ValorPago >= Aberto then
    BaixarTitulo(Id)
  else
    Executar('update receber set valor=' + NumeroSQL(Aberto - ValorPago) + ' where id=' + IntToStr(Id));
end;

function SQLReceber: string;
begin
  Result := 'select r.id as "Cod", c.nome as "Cliente", r.vencimento as "Vencimento", r.valor as "Valor", case r.pago when 1 then ''Sim'' else ''Nao'' end as "Pago" from receber r ' +
    'join pedidos p on p.id=r.pedido_id join clientes c on c.id=p.cliente_id order by r.vencimento';
end;

end.
