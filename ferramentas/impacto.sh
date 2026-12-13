#!/usr/bin/env bash
# impacto.sh — mostra o que mudou e QUEM usa o que mudou, com alarmes. Sem IA, sem gastar token.
# O Nemotron roda isto e cola a saída pro Claude: o Claude já recebe o diff e a lista
# de quem foi afetado, em vez de reler o projeto.
# Uso: ./ferramentas/impacto.sh           (mudanças ainda não commitadas, vs HEAD)
#      ./ferramentas/impacto.sh <ref>     (compara com um commit/branch, ex.: HEAD~1)
set -eu
cd "$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"
BASE="${1:-HEAD}"
RAIZ=$(pwd)

analisa() {

echo "== Arquivos mudados (vs $BASE) =="
FILES=$( { git diff --name-only "$BASE" -- . ':(exclude)*dist/*' ':(exclude)backups/*'; git ls-files --others --exclude-standard -- . ':(exclude)*dist/*' ':(exclude)backups/*' | grep -E '\.(py|js|mjs|jsx|sh)$'; } 2>/dev/null | sort -u || true)
NOVOS=$(git ls-files --others --exclude-standard -- . ':(exclude)*dist/*' ':(exclude)backups/*' 2>/dev/null | grep -E '\.(py|js|mjs|jsx|sh)$' || true)
difftudo() { git diff "$BASE" -- "$@" 2>/dev/null || true; for n in $NOVOS; do case "$*:$n" in *exclude*:ferramentas/*.sh) continue;; esac; git diff --no-index /dev/null "$n" 2>/dev/null || true; done; }
if [ -z "$FILES" ]; then echo "  (nenhum)"; return 0; fi
echo "$FILES" | sed 's/^/  /'

DIFF=$(difftudo $FILES)
GREP_SRC="grep -rnE --include=*.py --include=*.js --include=*.mjs --include=*.jsx --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=backups"

# nomes definidos nas linhas alteradas
SYMS=$(printf '%s\n' "$DIFF" | grep -E '^[+-]' | grep -vE '^[+-]{3}' \
  | grep -oE '(def|function|const|let|var|class)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*' \
  | awk '{print $NF}' | sort -u | awk 'length>=3' || true)

echo
echo "== Nomes mudados (funções/constantes) =="
if [ -z "$SYMS" ]; then echo "  (nenhum identificado)"; else echo "$SYMS" | sed 's/^/  /'; fi

echo
echo "== Quem usa cada nome, e alarmes =="
OCORRENCIAS=""
if [ -n "$SYMS" ]; then
  PADRAO_NOMES=$(printf '%s\n' "$SYMS" | paste -sd '|' -)
  OCORRENCIAS=$($GREP_SRC "\\b($PADRAO_NOMES)\\b" . 2>/dev/null || true)
fi
for s in $SYMS; do
  LINHAS_DO_NOME=$(printf '%s\n' "$OCORRENCIAS" | grep -E ":[0-9]+:.*\\b$s\\b" || true)
  PADRAO_DEF="(def|function|const|let|var|class)[[:space:]]+$s\\b"
  USOS=$(printf '%s\n' "$LINHAS_DO_NOME" | grep -vE "$PADRAO_DEF" | grep -vE ':[0-9]+:[[:space:]]*(//|#|\*|/\*)' || true)
  DEFNOW=$(printf '%s\n' "$LINHAS_DO_NOME" | grep -E "$PADRAO_DEF" || true)
  echo "- $s"
  if [ -n "$USOS" ]; then echo "$USOS" | sed 's/^/    /' | head -20; else echo "    (ninguém usa)"; fi
  if [ -n "$DEFNOW" ] && [ -z "$USOS" ]; then echo "    ** DEFINIDA MAS NINGUEM USA — morta, ou trocou o nome nas chamadas?"; fi
  if [ -z "$DEFNOW" ] && [ -n "$USOS" ]; then echo "    ** USADA MAS A DEFINICAO SUMIU — renomeou/apagou e esqueceu quem chama (licao 11)"; fi
done

echo
echo "== Funcoes com argumentos alterados (confira as chamadas acima) =="
ASSIN=$(printf '%s\n' "$DIFF" | grep -E '^[+-]' | grep -vE '^[+-]{3}' \
  | grep -E '(def|function)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\(' \
  | sed 's/^[+-]/  /' | sort -u || true)
if [ -z "$ASSIN" ]; then echo "  (nenhuma)"; else echo "$ASSIN"; fi

echo
echo "== Varredura de perigo nas linhas ADICIONADAS =="
ADD=$(difftudo $FILES ':(exclude)ferramentas/*.sh' | grep -E '^\+' | grep -vE '^\+{3}' || true)
# Texto (.md: diário, lotes, relatórios) só passa pela busca de chave; os outros alarmes são de código.
ADD_COD=$(difftudo $FILES ':(exclude)ferramentas/*.sh' ':(exclude)*.md' | grep -E '^\+' | grep -vE '^\+{3}' || true)
# Para o check de dry_run, exclui também arquivos de teste (test_*.py, *_test.py) que simulam modos legítimos
ADD_COD_SEM_TESTE=$(printf '%s\n' "$ADD_COD" | grep -vE '(^|/)test_[^/]+\.py$|(^|/)[^/]+_test\.py$' || true)
alarme() { printf '%s\n' "$ADD_COD_SEM_TESTE" | grep -inE "$1" | sed "s|^|  ** $2: |" || true; }
alarme_tudo() { printf '%s\n' "$ADD" | grep -inE "$1" | sed "s|^|  ** $2: |" || true; }
alarme '"dry_run"[[:space:]]*:[[:space:]]*false|dry_run[[:space:]]*=[[:space:]]*False' 'dry_run DESLIGADO'
alarme '0\.0\.0\.0' 'bind 0.0.0.0 (expoe na rede)'
alarme_tudo '(api_key|apikey|secret|token|password|senha)[[:space:]]*[:=]+[[:space:]]*[^[:space:]]{8,}' 'parece chave/senha escrita no codigo'
alarme 'console\.log|(^|[^A-Za-z_.])print\(' 'print/console.log de debug?'
alarme 'rm[[:space:]]+-rf' 'rm -rf'
echo "  (se nao apareceu ** acima, nada suspeito)"

echo
echo "== Conferidor gratis do Python (ruff: erro + pegadinha de logica) =="
PY=$(echo "$FILES" | grep '\.py$' || true)
if [ -z "$PY" ]; then echo "  (nenhum .py mudou)"; else
  ARQUIVOS_PY=()
  while IFS= read -r f; do
    if [ -f "$f" ]; then ARQUIVOS_PY+=("$f"); fi
  done <<< "$PY"
  if [ "${#ARQUIVOS_PY[@]}" -gt 0 ]; then
    uvx ruff check --select F,E9,B "${ARQUIVOS_PY[@]}" 2>/dev/null || true
  fi
  echo "  (se nao apareceu nada acima, o ruff nao achou problema)"
fi
}

echo "######## escritorio ########"
analisa
if [ -d "$RAIZ/ai-office/.git" ]; then
  echo; echo "######## ai-office (sala 3D, repo separado) ########"
  cd "$RAIZ/ai-office"; analisa; cd "$RAIZ"
fi
