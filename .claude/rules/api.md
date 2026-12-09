---
paths: ["api/**"]
---
# Regras da API (`api/`)

- **Toda rota exige empresa.** O cabeçalho `X-Empresa` é obrigatório: sem ele, 401; empresa que não está em `api/empresas.json`, 403. Rota nova passa pela mesma verificação (`ExigirEmpresa`) antes de qualquer cálculo ou leitura.
- **Nenhum dado de uma empresa aparece para outra.** A resposta só traz dados da empresa do cabeçalho; nada de cache, variável global ou arquivo compartilhado entre empresas. Dado novo por empresa vai separado por empresa (pasta, arquivo ou coluna `empresa`), nunca misturado.
- **A regra de cálculo não se copia, se usa.** Cálculo de pedido vem de `src/vendas/uCalculoPedido.pas` (`CalcularPedido`). Não reimplemente desconto, imposto ou frete na API; se a regra precisar mudar, mude a unit, que a tela e a API compartilham.
- A API é console puro (`fphttpapp`, `fpjson`), sem LCL e sem `uGlobais`; só units do ERP que não dependem de tela.
- Valide a entrada (uf, tipo, subtotal) e responda JSON de erro com o código HTTP certo, nunca uma exceção sem tratar.
