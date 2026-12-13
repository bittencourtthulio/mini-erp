unit uCompra;

{$mode delphi}{$H+}

interface

uses
  SysUtils;

function RegistrarCompra(FornecedorId, ProdutoId: Integer; Qtd, Custo: Double): Boolean;
function SQLCompras: string;
function SQLComprasFornecedor(FornecedorId: Integer): string;

implementation

uses
  uConexao, uFormatacao, uEstoque, uLog;

function RegistrarCompra(FornecedorId, ProdutoId: Integer; Qtd, Custo: Double): Boolean;
begin
  Result := False;
  if (Qtd <= 0) or (Custo <= 0) then
    Exit;
  Executar('insert into compras(fornecedor_id,produto_id,data,qtd,custo) values(' + IntToStr(FornecedorId) + ',' +
    IntToStr(ProdutoId) + ',' + QuotedStr(DataSQL(Date)) + ',' + NumeroSQL(Qtd) + ',' + NumeroSQL(Custo) + ')');
  EntradaEstoque(ProdutoId, Qtd);
  // o último custo substitui o anterior
  Executar('update produtos set custo=' + NumeroSQL(Custo) + ' where id=' + IntToStr(ProdutoId));
  Executar('insert into pagar(fornecedor,vencimento,valor,pago) values((select nome from fornecedores where id=' +
    IntToStr(FornecedorId) + '),' + QuotedStr(DataSQL(Date + 28)) + ',' + NumeroSQL(Qtd * Custo) + ',0)');
  Registrar('compra registrada');
  Result := True;
end;

function SQLCompras: string;
begin
  Result := 'select c.id as "Cod", c.data as "Data", f.nome as "Fornecedor", p.nome as "Produto", c.qtd as "Qtd", c.custo as "Custo" ' +
    'from compras c join fornecedores f on f.id=c.fornecedor_id join produtos p on p.id=c.produto_id order by c.id desc';
end;

function SQLComprasFornecedor(FornecedorId: Integer): string;
begin
  Result := 'select c.data as "Data", coalesce(p.nome, ''Produto #'' || c.produto_id) as "Produto", ' +
    'c.qtd as "Qtd", c.custo as "Custo", round(c.qtd*c.custo, 2) as "Total" ' +
    'from compras c left join produtos p on p.id=c.produto_id ' +
    'where c.fornecedor_id=' + IntToStr(FornecedorId) + ' order by c.data desc, c.id desc';
end;

end.
