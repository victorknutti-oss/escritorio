# Escritório

Um escritório local onde agentes de IA trabalham em fila.

Cada agente recebe **um item por vez**. Quando termina, deixa um checkpoint escrito e um
prompt de retomada. O item seguinte vai numa conversa nova, para o contexto não inchar e
para outra pessoa conseguir conferir o que aconteceu.

A ideia é simples: a maioria das ferramentas de agente supõe uma sessão longa e um dono.
Esta supõe muitos turnos curtos, vários agentes e uma pessoa que precisa de rastro.

## Como funciona

- `ferramentas/nemo-loop.py` — o motor. Lê a fila de cada agente, checa se ele está parado,
  abre a conversa, entrega o item, espera o fim, grava o checkpoint e chama a checagem.
- `ferramentas/fila.py` — o controle manual. Mostra onde cada agente está, libera, segura,
  manda recado e reinicia o item numa conversa nova.
- `ferramentas/pronto-nemo.sh` — o portão. O item só é aceito se a checagem da área passar.
- `ferramentas/impacto.sh` — varre o que mudou e alarma em caso de coisa suspeita: chave
  escrita no código, `dry_run` desligado, arquivo de dinheiro tocado.
- `ferramentas/checa.sh`, `escala.sh`, `mede-calls.mjs`, `mede-fps.mjs` — checagem e medida
  da cena 3D.
- `docs/` — o desenho: a equipe, as partes da casa, as salas, as regras de revisão e as
  lições que vieram de erro de verdade.

O estado da fila fica **fora do projeto**, em `~/.local/share/escritorio-fila/`, para que
nenhum agente esbarre no arquivo do outro.

## O que você precisa mudar para rodar

Este é um projeto de uma máquina só. Antes de usar, ajuste:

1. `ferramentas/nemo-loop.py`: o caminho do `opencode-cli`, o banco de sessões e o dicionário
   `AGENTS` (ids de sessão e modelo de cada agente).
2. `ferramentas/fila.py`: os arquivos `areas/fila-lotes-n<N>.md`, um `## Lote k` por item.
3. `ferramentas/pronto-nemo.sh`: o comando de checagem de cada área.

## Aviso

O projeto nasceu como área de trabalho pessoal. O código funciona, mas tem caminho fixo e
nome de agente fixo. Trate como exemplo, não como instalação de um comando.

Licença: MIT, se nada nos `licencas/` deste repositório disser o contrário. Os créditos de
terceiros estão em `docs/CREDITOS.md`.
