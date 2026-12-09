# Revisão — ciclo 7 (API web console, porta 8090)

Escopo: api/api.lpr, api/empresas.json, api/rodar.sh, .claude/rules/api.md, .claude/commands/entregar.md, .gitignore.
`git status`/`git diff -- src`: nada em src/ mudou (só `.gitignore` modificado, +5 linhas de api/). Codificação dos 6 arquivos Windows-1252 intacta (não tocados).
Compilação: `bash api/rodar.sh build` -> "compilado" (Win64, FPC 3.2.2). Servidor subido por alguns segundos para testes com curl e encerrado (taskkill); nenhuma escuta ficou na 8090.

## Conferido e OK
- (1) Sem X-Empresa -> 401 JSON; `outra` -> 403 JSON; `serrana`, SP, A, 1000 -> 200 `{"empresa":"serrana","subtotal":1000.00,"desconto":100.00,"imposto":162.00,"frete":0.00,"total":1062.00}`.
- (2) api.lpr:122 chama `CalcularPedido(Tipo, UF, Subtotal)` de src/vendas/uCalculoPedido.pas; nenhuma regra copiada. uCalculoPedido/uDesconto só usam SysUtils (sem LCL/uGlobais).
- (3) Única global é `Empresas` (lista somente leitura carregada no início); `Threaded := False`; nada por empresa é guardado.
- (5) `StringToJSONString(Empresa)` entre aspas (api.lpr:98); empresa já está restrita à lista, então não há injeção via cabeçalho. Cabeçalho não é usado em caminho de arquivo (sem path traversal).
- empresas.json lido por `ExtractFilePath(ParamStr(0))` (api.lpr:27): não depende do diretório corrente.
- (6) rodar.sh: `cd "$(dirname "$0")"`, `-Fu../src/vendas`; ramo Darwin com `-FD"$HOME/lazarus/ld-classic-shim"` e `-XR"$(xcrun --sdk macosx --show-sdk-path)"`; ramo MINGW/MSYS compila e `exec ./api` resolve api.exe no Git Bash.
- (7) .claude/rules/api.md: frontmatter `paths: ["api/**"]` e as três regras (toda rota exige empresa; nenhum dado cruza empresas; regra de cálculo se usa, não se copia).
- (8) .claude/commands/entregar.md: plano, lições, implementar, testes, revisor, resposta (6 etapas).

## Problemas
1. api/api.lpr:76-83 (`LerSubtotal`) — sem limite superior nem checagem de finito. `subtotal=Inf` passa (`TryStrToFloat` aceita "Inf", e Inf >= 0) e `subtotal=1e308` estoura em `CalcularPedido`: ambos retornam **HTTP 500 em HTML com stack trace** ("Invalid floating point operation" / "Floating point overflow"). Viola o critério 4 (erro vira JSON com código certo, "nunca uma exceção sem tratar" — a própria regra em .claude/rules/api.md) e expõe endereços internos. Testado com curl.
2. api/api.lpr:86-92 (`Dinheiro`) — `subtotal=1e300` responde 200 com `"subtotal":1E300,"desconto":1.3E299` — `FormatFloat('0.00')` cai em notação científica para valores grandes; quebra "números com duas casas" (critério 5). Mesmo conserto do item 1: limitar o subtotal (ex.: <= 1e9) e rejeitar com 400.
3. api/api.lpr:116-122 / sem tratador global — rota inexistente (`/x`) e método errado (POST) devolvem 404/405 em **HTML com stack trace**, não JSON. Não vaza dado de empresa (nenhuma rota fura `ExigirEmpresa`), mas contraria o critério 4. Faltam `HTTPRouter` default route / `Application.OnShowRequestException` (ou try..except na rota) devolvendo JSON.
4. api/api.lpr:18,67 — `Empresas` é TStringList com `CaseSensitive = False` (padrão): `X-Empresa: SERRANA` é aceito e ecoado como `"SERRANA"`. Hoje inofensivo, mas a identidade da empresa não é canônica; quando houver dado separado por empresa (pasta/arquivo/coluna, regra 2), `SERRANA` e `serrana` virariam chaves distintas. Usar `CaseSensitive := True` ou devolver o id canônico da lista.
5. (menor) api/api.lpr:31-34 — se empresas.json não tiver a chave `empresas`, `FindPath` devolve nil e o `as TJSONArray`/`Lista.Count` dá access violation sem mensagem clara na subida. Falha cedo, mas sem diagnóstico.
6. (menor, macOS) api/rodar.sh:11 — padrão `FPC=/opt/homebrew/bin/fpc` só existe em Apple Silicon com Homebrew; em Intel/instalador oficial (/usr/local/bin/fpc) precisa `FPC=...`. Sugestão: `command -v fpc` como fallback.
7. (menor) .claude/commands/entregar.md — as etapas estão numeradas 1–6, não a–f; o conteúdo corresponde às seis etapas pedidas.

## Veredito
REPROVADO — itens 1 a 3 (critérios 4 e 5): entrada válida sintaticamente (`Inf`, `1e308`, `1e300`) e rotas/métodos desconhecidos geram HTML com stack trace ou números fora do formato. Item 4 recomendado antes de qualquer dado por empresa. Itens 5–7 não bloqueiam.

## Segunda revisão
Compilado com `bash api/rodar.sh build` ("compilado"); servidor subido por poucos segundos, testado com curl e encerrado (`taskkill //F //IM api.exe`).

1. Item 1 — RESOLVIDO. api.lpr:83-84 rejeita NaN/Inf e exige 0 <= subtotal <= 1e9. `Inf`, `NaN`, `1e308` -> 400 JSON.
2. Item 2 — RESOLVIDO. `1e300` -> 400 JSON; `1000000000` -> 200 com `"total":1026600000.00` (duas casas, sem notação científica).
3. Item 3 — RESOLVIDO. api.lpr:152 `RegisterRoute('*', rmAll, @RotaNaoEncontrada, True)` funciona como rota padrão: `/`, `/x`, `/pedido`, `/pedido/calcular/extra` -> 404 JSON com empresa; 401 sem; 403 com `outra`. POST em /pedido/calcular -> 405 JSON (com empresa) / 401 (sem). DELETE /x -> 404 JSON.
4. Item 4 — RESOLVIDO. api.lpr:29 `CaseSensitive := True`; `X-Empresa: SERRANA` -> 403.
5. Item 5 — RESOLVIDO. api.lpr:34-35 levanta exceção com mensagem clara se faltar a lista `empresas`. (Resta: elemento sem `id` ou que não seja objeto ainda falha sem mensagem própria; menor, não bloqueia.)
6. Item 6 — RESOLVIDO. rodar.sh:11 `${FPC:-$(command -v fpc || echo /opt/homebrew/bin/fpc)}`.
7. Item 7 — RESOLVIDO. entregar.md usa (a)–(f) com as seis etapas.

Regressão: nenhum caminho responde sem `ExigirEmpresa` (as duas rotas chamam antes de qualquer outra coisa; o 405 também vem depois da empresa). O `try..except` em api.lpr:130-137 devolve 500 JSON "erro interno" sem registrar a exceção em lugar nenhum (nem WriteLn em stderr): não vaza para o cliente, mas esconde o diagnóstico de quem opera. Observação menor, não bloqueia (com a validação atual não há caminho conhecido que chegue lá).

### Veredito
APROVADO — os 7 itens foram resolvidos e não há regressão de exigência de empresa. Sugestões menores: registrar a exceção no `except` (WriteLn em stderr com `E.ClassName`/`E.Message`) e validar `id` em empresas.json.
