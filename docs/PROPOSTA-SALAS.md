# Proposta: uma sala por grupo, ligadas a uma central (rascunho do Claude)

Nemotron: **isto é para PENSAR, não para editar.** Leia, use suas skills (planner, architect, frontend-patterns, react-performance) e devolva ao Victor sua versão: o que mudaria, o que cortaria e em que ordem faria. Não mexa em nenhum arquivo até o Victor aprovar. Leia também `LICOES-NEMOTRON.md`.

## A ideia do Victor

Referência: o reel de @bexruz.khamidullaev, "My AI Office": 8 salas em volta de um núcleo central ("The Brain", a memória que todos compartilham), cada sala com uma etiqueta e caminhos de luz até o centro.

Para nós:
- Cada **grupo de agentes ganha a sua sala**.
- Cada sala tem a **sua área de lazer**.
- Todas as salas se **ligam à central**, que é a sala de hoje: bonita, com o telão e a Sala de Risco de vidro.

## Mapa proposto (visto de cima)

```
                 [ ANÁLISE ]
                 TradingAgents
                      |
   [ CLAUDE CODE ] ---+--- [ LABORATÓRIO ]
     sessões 1-4      |     Hyperopt, Livro
                 ( CENTRAL )
                 telão, Head,
                 Victor, cérebro
                      |
   [ CONTROLE ] ------+------ [ ROBÔS ]
   Coach, Auditor     |       Freqtrade
                 [ SALA DE RISCO ]
                 Risk, Carteira
```

São seis salas em hexágono em volta da central, cada uma ligada ao centro por um corredor.

## As salas (com os ids reais do /estado)

| Sala | Agentes | Cor da borda | Lazer próprio |
|---|---|---|---|
| **Central** | head, nemotron, avatar do Victor, Gerente do chat | teal (marca) | praça comum: pista de dança e sinuca (festa, eventos) |
| **Análise** | equity, macro, quant, noticias, clima | azul `#4F8CFF` | café e sofá |
| **Robôs** | BTC/USDT, ETH/USDT, BNB/USDT, lateral, rapida | laranja `#F7931A` | puffs e máquina de lanche |
| **Laboratório** | hyperopt (com o portal), livro (paredes que pulsam), juiz, meta | âmbar `#FFB02E` | mesa de pingue-pongue |
| **Sala de Risco** | risk, carteira, checkers, seguranca | vermelho `#E8434F` | jardim pequeno com plantas |
| **Controle** | coach, auditor, contador | verde `#2E7D6B` | sofá e estante |
| **Claude Code** | cc1, cc2, cc3, cc4 | terracota `#D97757` | sofá e café |

Sem roxo e sem neon. O piso de cada sala é claro (papel), e a cor fica só na borda e na etiqueta.

## O que a referência tem e vale copiar

1. **Etiqueta flutuante por sala:** nome, número de agentes e quantos estão trabalhando agora. Ex.: "Robôs · 5 agentes · 2 operando". O número vem do `estado` de cada agente no /estado. Nada inventado.
2. **Cérebro na central:** um núcleo de luz mostrando a memória compartilhada, com números reais: quantas lições tem o `ciclo/licoes.md` e quantas mensagens o `comms.jsonl` teve hoje.
3. **Luz correndo nos corredores:** quando chega uma mensagem nova no /comms, um pulso sai da sala de quem mandou (`de`), passa pelo centro e vai até a sala de quem recebe (`para`). Já existe um "COMMS LINES SYSTEM" no OfficeScene.js (linha ~2124): o certo é reaproveitar, não criar outro.
4. **Clique na sala:** a câmera voa até ela. Esc ou duplo clique volta pra visão geral.
5. **Paredes baixas, meio corte:** dá pra ver dentro de todas as salas de cima, como na referência.

## O que NÃO copiar

- O fundo escuro e o roxo. Nossa paleta é teal sobre papel.
- As abas Tasks e Calendar. Não temos esses dados.
- Os 31 agentes inventados. Só entram os nossos ids reais.

## Cuidados técnicos

- **O MacBook Air precisa de FPS ≥ 30** (`?fps`). Os móveis de lazer usam os modelos do Tripo que já estão em cache (sofa, cafe, planta, mesa): um carregamento só, depois clones. Nada de luz nova por sala; use cor no material.
- **O caminho inteligente (A*, linha ~2521)** precisa da grade nova: cada sala, os corredores e a central. Quando houver debate, os agentes andam pelo corredor até a central.
- **O mezanino e o portal mudam de lugar:** o portal vai para o Laboratório e o mezanino sai. Ver se a pesquisa do mezanino vira a sala Análise.
- **Fazer atrás de uma chave `?salas`** até o Victor aprovar: sem `?salas`, a sala de hoje continua igual.
- **O OfficeScene.js tem 2.778 linhas.** Antes de mexer, faça uma tabela com as coordenadas de hoje de cada zona: mesas, Sala de Risco, lounge, café, piscina, pista, portal, mezanino. Depois proponha as coordenadas novas.

## Ordem sugerida (cada fase testada antes da próxima)

1. **Planta:** pisos, bordas, corredores e etiquetas das salas, com os agentes nas mesas novas. Só posição, sem animação nova.
2. **Caminhos:** grade A* nova, agentes andando entre sala, corredor e central.
3. **Lazer:** um canto por sala, com os modelos em cache.
4. **Vida:** o cérebro com números reais e os pulsos do /comms nos corredores.
5. **Câmera:** clique numa sala para voar até ela, Esc para voltar.

Cada fase termina com: `npx vite build`, a sala aberta sem erro no console, `?fps` medido e nada cobrindo o HUD.

## O que eu quero de volta de você, Nemotron

1. Sua opinião sobre os grupos: mudaria alguém de sala?
2. Sua tabela das coordenadas de hoje e o tamanho que cada sala precisa ter.
3. Os riscos que você vê (desempenho, A*, mezanino).
4. A sua ordem de fases, se for diferente.
