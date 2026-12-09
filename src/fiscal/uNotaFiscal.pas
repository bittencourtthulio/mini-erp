unit uNotaFiscal;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

// emite a nota do pedido; falhas (pedido inexistente, sem itens, nota duplicada) levantam excecao
function EmitirNota(PedidoId: Integer): string;

implementation

uses
  uConexao, uFuncoes, uFormatacao, uImpostos, uCFOP;

const
  UF_EMITENTE = 'SP';

function EmitirNota(PedidoId: Integer): string;
var total, icms: Double; num: Integer; uf: string;
begin
  total := CalculaNota(PedidoId, icms);
  uf := PegaUF(StrToInt(Valor('select cliente_id from pedidos where id=' + IntToStr(PedidoId))));
  IniciarLote;
  try
    num := ProximoId('notas') + 1000;
    Executar('insert into notas(pedido_id,numero,valor,icms) values(' + IntToStr(PedidoId) + ',' +
      IntToStr(num) + ',' + NumeroSQL(total) + ',' + NumeroSQL(icms) + ')');
    ConfirmarLote;
  except
    DesfazerLote;
    raise;
  end;
  Result := 'Nota ' + IntToStr(num) + ' emitida. CFOP ' + CFOPVenda(UF_EMITENTE, uf) +
    ' - Valor da operacao: ' + Formata1(total) + ' - ICMS: ' + Formata1(icms);
end;

end.
