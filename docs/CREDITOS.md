# Escritório dos Agentes: créditos

Compilação feita em 10/12/2026 a partir de projetos de código aberto. As licenças originais estão em `licencas/`.

| Projeto | Licença | O que veio dele |
|---|---|---|
| [AI Office](https://github.com/Gaurav2693/ai-office) (Gaurav Mishra), commit `028295a` | MIT | Base visual: escritório 3D, mesas, sala de reunião, personagens, recepção, modo noite (pasta `ai-office/`, alterada) |
| [Pixel Agents](https://github.com/pixel-agents-hq/pixel-agents) (Pablo De Lucca), commit `4dd14d6` | MIT | Ideia e tempos para transformar sessões do Claude Code em funcionários (reescrito em Python em `escritorio.py`, sem hooks) |
| [Claw3D](https://github.com/iamlukethedev/claw3d) (Luke The Dev), commit `51337f7` | MIT | Algoritmo de caminho (grade + A*) para os bonecos desviarem dos móveis (adaptado em `ai-office/src/scene/OfficeScene.js`) |
| [Taste Skill](https://github.com/Leonxlnx/taste-skill) (Leonxlnx), commit `952435f` | MIT | Paleta, fontes e o efeito de fundo "dot-terrain" (pasta `ai-office/public/fx`) |
| [TradingAgents](https://github.com/TauricResearch/TradingAgents), commit `647ae8b` | Apache-2.0 | Cargos e cores dos analistas; o escritório lê as sessões salvas dele |

Feito por nós: servidor `escritorio.py` (Freqtrade, backtest, Hyperopt, TradingAgents, sessões do Claude Code), sinuca, pista de dança, zona de ejetados, cantos de descanso e tradução.

Só leitura e visualização: nada aqui envia ordem de compra ou venda.
