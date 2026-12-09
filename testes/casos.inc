// Casos de caracterização da área de pedido. Congelam o que o sistema FAZ HOJE (inclusive o que está errado).
// Preços: 1=25,00  2=189,90  3=250,00  4=329,90  5=79,99  7=89,90.  Clientes: 1=A/SP  2=B/RJ  3=C/MG  4=A/PR  5=A/RJ  6=C/SP.

// Limite de frete: sub - desc exatamente 500 (cliente C, sem desconto): frete zero.
Pedido('C SP, subtotal exato 500 (sem frete)', 6, [3, 2]);
// Logo abaixo de 500: paga frete.
Pedido('C SP, 475 (paga frete)', 6, [1, 19]);
// Limite de 1000 para o +3%: exatamente 1000 não ganha; cliente A só tem os 10%.
Pedido('A SP, subtotal exato 1000 (sem +3%)', 1, [3, 4]);
// Acima de 1000: ganha o +3% mesmo sendo tipo C.
Pedido('C SP, 1025 (+3% acima de 1000)', 6, [3, 4, 1, 1]);
// Tipo B em RJ: desconto de 5% e imposto de 20%, com truncamento dos centavos.
Pedido('B RJ, 569,70 (trunca centavos)', 2, [2, 3]);
// Tipo C em MG abaixo de 500: paga frete, sem desconto.
Pedido('C MG, 329,90 (frete e sem desconto)', 3, [4, 1]);
// Tipo A em PR (alíquota de outros estados) acima de 1000: 10% + 3%.
Pedido('A PR, 1139,40 (13% e imposto 12%)', 4, [2, 6]);
// Subtotal 539,40 passa de 500, mas depois do desconto fica abaixo: paga frete.
Pedido('A RJ, 539,40 (sub >= 500, paga frete)', 5, [7, 6]);

// Relatório de vendas e comissão, uma vez, depois de todos os pedidos.
Conferencia('depois dos 8 pedidos', 8);
