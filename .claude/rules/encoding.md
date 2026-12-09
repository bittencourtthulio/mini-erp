---
paths: ["src/**/*.pas"]
---
# Codificação dos arquivos `.pas`

Alguns arquivos estão em **Windows-1252** (não são UTF-8 válido). **Nunca regrave um arquivo em UTF-8**: os acentos viram lixo e o diff do arquivo inteiro muda.

Arquivos em Windows-1252 (verificados byte a byte: decodificação UTF-8 estrita falha):
- `src/cadastros/uCliente.pas`
- `src/comum/uFuncoes.pas`
- `src/financeiro/uContasReceber.pas`
- `src/fiscal/uImpostos.pas`
- `src/relatorios/uRelVendas.pas`
- `src/telas/uFrmPedido.pas`

Os demais `.pas` são UTF-8 ou ASCII puro, com quebra de linha CRLF.

## Como descobrir antes de editar
- Procure byte inválido em UTF-8, no PowerShell: `try { (New-Object Text.UTF8Encoding($false,$true)).GetString([IO.File]::ReadAllBytes($f)) | Out-Null; 'utf8/ascii' } catch { 'windows-1252' }`.
- Ou `file arquivo.pas` (Git Bash): "ISO-8859 text" indica Windows-1252.
- Se a lista acima não incluir o arquivo, confira mesmo assim. A lista pode estar desatualizada.

## Como editar um arquivo Windows-1252
- Edite por bytes ou com ferramenta que preserve a codificação (leitura e gravação com `Encoding.GetEncoding(1252)`). Mantenha o CRLF.
- Depois de editar, rode `git diff --stat`: só as linhas alteradas devem aparecer. O arquivo inteiro como alterado indica que a codificação ou o CRLF foi trocado; desfaça e refaça.
