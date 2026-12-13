unit uRelLimiteCredito;

{$mode delphi}{$H+}

interface

function SQLRelLimiteCredito: string;

implementation

function SQLRelLimiteCredito: string;
begin
  Result := 'select nome as "Nome", limite as "Limite", aberto as "Em aberto", ' +
    'round(limite - aberto, 2) as "Disponivel", ' +
    'case when limite > 0 then 100.0 * aberto / limite else 0.0 end as "Usado %" ' +
    'from (select c.id, c.nome, coalesce(c.limite, 0.0) as limite, ' +
    'round(coalesce(sum(r.valor), 0.0), 2) as aberto ' +
    'from clientes c left join pedidos p on p.cliente_id=c.id ' +
    'left join receber r on r.pedido_id=p.id and r.pago=0 ' +
    'group by c.id, c.nome, c.limite) ' +
    'order by 5 desc, nome, id';
end;

end.
