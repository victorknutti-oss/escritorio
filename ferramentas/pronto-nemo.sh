#!/bin/zsh
# pronto-nemo.sh ("Pronto-Nemo", a cópia da revisão feita pro Nemotron) — responde PRONTO ou NÃO PRONTO, sem opinião. Sem IA, sem gastar token.
# Regra (Victor, 11/12): ninguém diz "pronto" sem esta máquina dizer PRONTO. Cole a saída inteira.
# Junta: checa.sh (build, salas abrem, segurança) + impacto.sh (código morto, perigo)
#        + draw calls MEDIDOS (nada de "estimado") + git diff --check.
# Uso: ./ferramentas/pronto-nemo.sh            = Pronto-Nemo 1 (Design: Prédio)
#      ./ferramentas/pronto-nemo.sh trading    = Pronto-Nemo 2 (Trading: ciclo.py, prever, auditor, ~/freqtrade)
cd ~/projetos/escritorio || exit 1
export PATH="$HOME/.local/bin:$PATH"
motivos=()

confere_diff() {
  local saida
  if saida=$(git "$@" 2>&1); then
    echo "  limpo"
  else
    printf '%s\n' "$saida" | head
    motivos+=("git diff --check falhou ($*)")
  fi
}

if [ "$1" = "trading" ]; then
  echo "######## Pronto-Nemo 2 (Trading) ########"
  FT=~/freqtrade/user_data
  pys=( ${(f)"$( { git diff --name-only HEAD -- '*.py'; git ls-files --others --exclude-standard -- '*.py'; } | grep -v '^backups/' )"} )
  fts=( ${(f)"$(find $FT/strategies -name '*.py' -newer $FT/config.json 2>/dev/null)"} )
  echo "== 1/5 Python abre (py_compile) =="
  for f in $pys $fts; do [ -f "$f" ] || continue; python3 -m py_compile "$f" 2>&1 && echo "  ok $f" || motivos+=("Python quebrado: $f"); done
  echo; echo "== 2/5 erros de código (ruff F,E9,B) =="
  if [ ${#pys} -gt 0 ] || [ ${#fts} -gt 0 ]; then
    comando_ruff=()
    if command -v uvx >/dev/null 2>&1; then
      comando_ruff=(uvx ruff)
    elif command -v ruff >/dev/null 2>&1; then
      comando_ruff=(ruff)
    elif python3 -m ruff --version >/dev/null 2>&1; then
      comando_ruff=(python3 -m ruff)
    fi
    if (( ${#comando_ruff} == 0 )); then
      echo "  (ruff não instalado, pulando)"
    elif saida_ruff=$("${comando_ruff[@]}" check --select F,E9,B --quiet $pys $fts 2>&1); then
      echo "  limpo"
    else
      printf '%s\n' "$saida_ruff" | head -20
      motivos+=("ruff achou erro (nome indefinido, import morto, bug comum)")
    fi
  else echo "  (nenhum .py mudado)"; fi
  echo; echo "== 3/5 dinheiro real desligado =="
  configs=(config.json config_rapidas.json)
  if [ -f "$FT/config_freqai.json" ] || grep -qF 'user_data/config_freqai.json' ciclo.py; then
    configs+=(config_freqai.json)
  fi
  for config in $configs; do
    c="$FT/$config"
    if [ ! -r "$c" ]; then
      motivos+=("config ausente ou ilegível: $config")
    elif [ "$config" = "config_rapidas.json" ] && ! grep -qE '"dry_run"[[:space:]]*:' "$c"; then
      echo "  ok $config herda dry_run do config.json"
    elif [ "$(grep -Eo '"dry_run"[[:space:]]*:' "$c" | wc -l | tr -d ' ')" = "1" ] &&
      grep -qE '"dry_run"[[:space:]]*:[[:space:]]*true[[:space:]]*([,}]|$)' "$c"; then
      echo "  ok dry_run true em $config"
    else
      motivos+=("dry_run NÃO está true em $config")
    fi
  done
  echo; echo "== 4/5 segurança do escritório + perigo nas linhas novas =="
  comando_python=(python3)
  if command -v uv >/dev/null 2>&1; then
    comando_python=(uv run --no-project --with psutil python)
  fi
  if saida_seguranca=$("${comando_python[@]}" ferramentas/testa_seguranca.py 2>&1); then
    echo "  testa_seguranca: tudo passou"
  else
    printf '%s\n' "$saida_seguranca" | tail -5
    motivos+=("teste de segurança falhou")
  fi
  if ! impacto_saida=$(./ferramentas/impacto.sh 2>&1); then
    motivos+=("impacto.sh falhou")
  fi
  perigo=$(printf '%s\n' "$impacto_saida" | grep -E "\*\* (dry_run DESLIGADO|bind 0\.0\.0\.0|parece chave|rm -rf)" | sed 's/\(parece chave[^:]*:\).*/\1 [omitido]/')
  [ -n "$perigo" ] && { echo "$perigo"; motivos+=("impacto.sh: linha perigosa"); } || echo "  nenhuma linha perigosa"
  { git diff HEAD -U0 -- $pys; for n in $pys; do git ls-files --error-unmatch "$n" >/dev/null 2>&1 || git diff --no-index /dev/null "$n"; done; } 2>/dev/null | grep -E '^\+' | grep -vE '^\+{3}' | grep -E "claude[\"' ,]+-p|anthropic" | head -3 | sed 's/^/  LINHA NOVA: /' | grep . && motivos+=("linha nova chama o Claude no trading (gasta o limite do Victor)")
  echo; echo "== 5/5 git diff --check =="
  confere_diff diff --check HEAD -- '*.py'
  echo
  if [ ${#motivos[@]} -eq 0 ]; then
    echo "######## PRONTO ########"
    echo "(Abre, sem alarme, dry_run ligado. Ainda falta: backtest antes/depois com números e a revisão do Claude.)"; exit 0
  else
    echo "######## NÃO PRONTO ########"; for m in "${motivos[@]}"; do echo "  - $m"; done
    echo "Conserte e rode de novo. Não diga 'pronto' enquanto aparecer isto."; exit 1
  fi
fi

echo "== 1/4 checa.sh =="
if ! checa_saida=$(CENAS='/?predio' ./ferramentas/checa.sh 2>&1); then
  motivos+=("checa.sh retornou erro")
fi
printf '%s\n' "$checa_saida" | tail -8
# Só o Prédio conta desde 11/12 (Victor aposentou a Sala de Hoje e as Salas).
grep -q "OK predio" <<< "$checa_saida" || motivos+=("checa.sh não deu OK no Prédio")
grep -qE "FALHOU|QUEBROU" <<< "$checa_saida" && motivos+=("checa.sh acusou falha")
grep -qiE "RolldownError|Build failed|error during build|\[vite\].*error|^error" <<< "$checa_saida" && motivos+=("o build deu ERRO (o checa.sh deixou passar)")

echo; echo "== 2/4 impacto.sh (alarmes graves) =="
if ! impacto_saida=$(./ferramentas/impacto.sh 2>&1); then
  motivos+=("impacto.sh falhou")
fi
# Os alarmes de código do Design vêm da seção do ai-office. Segurança vale para ambos os repositórios.
impacto_design=$(printf '%s\n' "$impacto_saida" | sed -n '/^######## ai-office /,$p')
[ -n "$impacto_design" ] || motivos+=("impacto.sh não analisou o ai-office")
graves=$({
  grep -E '\*\* (DEFINIDA MAS NINGUEM USA|USADA MAS A DEFINICAO SUMIU)' <<< "$impacto_design"
  grep -E '\*\* (dry_run DESLIGADO|bind 0\.0\.0\.0|parece chave|rm -rf)' <<< "$impacto_saida"
} | sed 's/\(parece chave[^:]*:\).*/\1 [omitido]/')
avisos=$(grep -cE '\*\* print/console\.log' <<< "$impacto_design")
if [ -n "$graves" ]; then echo "$graves"; motivos+=("impacto.sh: alarme grave (veja acima)"); else echo "  nenhum alarme grave"; fi
[ "$avisos" -gt 0 ] && echo "  aviso: $avisos console.log/print novos (confira se é de debug; nas cenas 3D não pode)"
cena_log=$(grep -nE "console\.log" ai-office/src/scene/PredioScene.js ai-office/src/scene/comum.js 2>/dev/null | grep -vE ':[0-9]+:[[:space:]]*//')
[ -n "$cena_log" ] && { echo "$cena_log" | sed 's/^/  /'; motivos+=("console.log nas cenas 3D"); }

echo; echo "== 3/4 draw calls medidos (limite 150) =="
CENAS='/?predio' PW=$(ls -d ~/.npm/_npx/*/node_modules/playwright 2>/dev/null | head -1) node ferramentas/mede-calls.mjs || motivos+=("draw calls não medidos ou acima de 150")

echo; echo "== 4/4 diff e configuração do build =="
confere_diff diff --check HEAD
confere_diff -C ai-office diff --check HEAD
if grep -nE '^[[:space:]]*(minify|treeshake)[[:space:]]*:[[:space:]]*false([[:space:]]*[,}]|[[:space:]]*$)' ai-office/vite.config.js; then
  motivos+=("Vite com minify ou treeshake desativado")
fi

echo
if [ ${#motivos[@]} -eq 0 ]; then
  echo "######## PRONTO ########"
  echo "(Isto prova que abre, mede e não tem alarme. Ainda falta a revisão humana/Claude do que o pedido pedia.)"
  exit 0
else
  echo "######## NÃO PRONTO ########"
  for m in "${motivos[@]}"; do echo "  - $m"; done
  echo "Conserte e rode de novo. Não diga 'pronto' enquanto aparecer isto."
  exit 1
fi
