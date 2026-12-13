#!/bin/bash
# Escala um travamento do gerente: tenta o Codex; se ele falhar (limite, erro), tenta o Claude.
# Uso (só a fila chama): escala.sh <arquivo-do-pedido> <arquivo-da-resposta>
# A resposta termina com RESOLVIDO ou NAO_RESOLVIDO; a fila lê e decide se retoma.
set -u
PEDIDO="$1"; RESPOSTA="$2"; ROOT="$HOME/projetos/escritorio"
CODEX=/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex
cd "$ROOT" || exit 1
: > "$RESPOSTA"
if [ -x "$CODEX" ] && "$CODEX" exec -s workspace-write --add-dir "$HOME/freqtrade" -C "$ROOT" \
     -o "$RESPOSTA" "$(cat "$PEDIDO")" < /dev/null > "$RESPOSTA.log" 2>&1 \
   && grep -q "RESOLVIDO" "$RESPOSTA"; then
  echo "quem: Codex" >> "$RESPOSTA"; exit 0
fi
# Pedido pela entrada padrão (a lista de ferramentas engolia o pedido quando ia como argumento).
claude -p --permission-mode acceptEdits \
  --allowedTools "Read,Edit,Write,Grep,Glob,Bash(./ferramentas/*),Bash(python3 -m py_compile *),Bash(cp *)" \
  < "$PEDIDO" > "$RESPOSTA" 2>> "$RESPOSTA.log"
echo "quem: Claude" >> "$RESPOSTA"
# Os dois sem limite (falha na hora, sem gastar nada): marca LIMITE e a fila tenta de novo em 10 min.
if ! grep -q "RESOLVIDO" "$RESPOSTA" && grep -qiE "usage limit|rate limit|limit reached|hit your limit|try again at|quota" "$RESPOSTA" "$RESPOSTA.log"; then
  echo "LIMITE" >> "$RESPOSTA"
fi
