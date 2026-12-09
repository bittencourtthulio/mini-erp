#!/bin/bash
# Compila e roda os testes de caracterização. Saída 0 = nada mudou.
cd "$(dirname "$0")"
"$HOME/lazarus/lazbuild" --lazarusdir="$HOME/lazarus" --compiler=/opt/homebrew/bin/fpc --ws=cocoa testes.lpi > build.log 2>&1 || {
  echo "NAO COMPILOU:"; grep -E "Error|Fatal" build.log | head -12; exit 1; }
perl -e 'alarm 60; exec @ARGV' ./testes
