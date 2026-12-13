#!/bin/zsh
# Teste completo do Design. Rode ANTES de dizer "pronto": ./ferramentas/checa.sh
# 0) confere que os .py mudados ao menos abrem  1) build  2) abre o Prédio (?predio)  3) erros do console + print
cd ~/projetos/escritorio || exit 1
for f in $(git diff --name-only HEAD -- '*.py'); do
  [ -f "$f" ] || continue
  python3 -m py_compile "$f" 2>&1 || { echo "PYTHON QUEBROU: $f"; exit 1; }
done
uv run --no-project --with psutil python ferramentas/testa_seguranca.py || { echo "TESTE DE SEGURANCA FALHOU"; exit 1; }
cd ~/projetos/escritorio/ai-office || exit 1
npx vite build > /tmp/checa-build.txt 2>&1 || { grep -iE "error" /tmp/checa-build.txt | head -5; echo "BUILD FALHOU"; exit 1; }
grep -E "built in" /tmp/checa-build.txt
cd ~/projetos/escritorio
PW=$(ls -d ~/.npm/_npx/*/node_modules/playwright 2>/dev/null | head -1) node ferramentas/checa-sala.mjs
s=$?; echo "print: ferramentas/print-predio.png"; exit $s
