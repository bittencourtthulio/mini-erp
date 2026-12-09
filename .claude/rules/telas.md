---
paths: ["src/telas/**"]
---
# Regras para telas (`src/telas/`)

- **Tudo abre em modal.** O menu (`uFrmPrincipal.Abrir`) mostra um véu escuro e chama `Janela.ShowModal` com `PopupParent` no véu. Telas de cadastro abrem por cima da listagem: `PopupMode := pmExplicit`, `PopupParent := Self`, `ShowModal`, e depois recarregam a grade (`btnBuscarClick(nil)`). Exemplo: `AbrirCadastro` em `uFrmClientes.pas`.
- **Listagem e cadastro são telas separadas.** `uFrmX` lista e busca (grade + botões Novo/Editar/Excluir/Voltar); `uFrmXCad` edita um registro. A listagem passa o id por `FId` antes de abrir o cadastro. Cada tela tem `.pas` e `.lfm` e precisa estar no `uses` e nos `CreateForm` de `erp.lpr`.
- **Sem regra de negócio nova em evento de botão.** Os `btnXClick` só leem os campos, chamam uma função da unidade de domínio (`src/vendas`, `src/cadastros`, `src/financeiro`...) e atualizam a tela. Regra nova vai para a unidade de domínio, não para o `.pas` da tela.
- Ao editar `.pas` e `.lfm` juntos, mantenha os nomes de componentes e handlers iguais nos dois.
- Antes de editar qualquer `.pas`, veja `.claude/rules/encoding.md` (o `uFrmPedido.pas` está em Windows-1252).
