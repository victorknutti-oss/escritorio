# Escritório em duas partes

Cada parte anda na sua própria conversa (no Claude: uma conversa por área, dentro da conversa principal do Escritório). Ao abrir uma conversa nova, diga qual parte é e leia só o que é dela.

## Agentes de trading (o cérebro), um grupo por sala
Mesmas salas do REVISAO-SALAS-SPEC.md (juiz no Laboratório, decidido pelo Victor).
- **Equipe:** Claude, Nemotron, Codex. EQUIPE.md, mensageiro, DIARIO-EQUIPE.md, LICOES-NEMOTRON.md.
- **Central:** head, Gerente (chat /perguntar no escritorio.py), Victor. Pendente: G Gerente age (PEDIDO-GERENTE.md).
- **Análise:** equity, macro, quant, noticias, clima (analise.sh/TradingAgents, clima.py, prever.py). Pendente: N3 veto do clima.
- **Robôs:** BTC/USDT, ETH/USDT, BNB/USDT, lateral, rapida (~/freqtrade, só com backup e dry_run). Pendente: K trava de lucro, N2 robô de controle.
- **Laboratório:** hyperopt, livro, juiz (ciclo.py, livro.py). Pendente: N4 walk-forward.
- **Risco:** risk, carteira, checkers, seguranca, meta (risco_carteira.py, meta.py). Pendente: N5 limite da carteira.
- **Controle:** coach, auditor, contador (coach.py, auditor.py, ciclo/licoes.md). Pendente: N1 diário de decisões, L vigia + backup da noite.
- **Comum a todos:** escritorio.py (/estado), comms.py. Sempre dry_run, nada de ordem real nem conselho de investimento, nunca mostrar chave.

## Design (o que se vê)
- **Arquivos:** ai-office/ (src/scene/PredioScene.js, comum.js, components/ e public/modelos).
- **Fila atual:** `areas/fila-lotes-n4.md`, com todo o trabalho visual no Prédio.
- **Regras:** build, abertura do Prédio, console limpo e Pronto-Nemo de Design.

## Ponto de contato entre as duas
O /estado do escritorio.py: o trading produz os dados, o design só lê. Mudou um campo no /estado? Avisar a outra parte no DIARIO-EQUIPE.md.

## Onde paramos em cada área
areas/<área>.md: um resumo por área, atualizado ao fim de cada sessão.
