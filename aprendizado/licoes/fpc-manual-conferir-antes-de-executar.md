---
slug: fpc-manual-conferir-antes-de-executar
vezes: 1
ultima: 2026-12-08
---
**O que aconteceu:** duas compilações seguidas com `fpc` chamado à mão (LCL/cocoa, no scratchpad) falharam. Na segunda houve "Error while linking" e o comando ainda seguiu até um "no such file or directory" (código 127). O diário não mostra se a tarefa foi concluída depois.
**Causa:** a do erro de ligação é desconhecida (registro cortado). O código 127 indica, por inferência, que se tentou executar um binário que não foi gerado.
**Da próxima vez:** ao compilar programa de prova com `fpc` à mão, encadear a execução com `&&`, para o binário só rodar se a compilação e a ligação terminarem sem erro.
