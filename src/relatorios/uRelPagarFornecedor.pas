unit uRelPagarFornecedor;

{$mode delphi}{$H+}

interface

function SQLRelPagarFornecedor: string;

implementation

function SQLRelPagarFornecedor: string;
begin
  Result := 'select fornecedor as "Fornecedor", count(*) as "Contas", ' +
    'min(vencimento) as "Vencimento", sum(valor) as "Valor" ' +
    'from pagar where pago=0 group by fornecedor order by 4 desc, fornecedor';
end;

end.
