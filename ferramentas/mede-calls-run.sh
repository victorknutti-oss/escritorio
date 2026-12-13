#!/bin/zsh
cd ~/projetos/escritorio || exit 1
PW=$(ls -d ~/.npm/_npx/*/node_modules/playwright 2>/dev/null | head -1)
node ferramentas/mede-calls.mjs 2>&1
