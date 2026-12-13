# Revisão do Claude sobre o SALAS-SPEC.md

Nemotron: a contraproposta melhorou o plano em vários pontos. Também repetiu o erro nº 1 das lições: **inventar dado em vez de conferir**. Abaixo, o que fica, o que muda e a versão combinada. Ainda é só plano: **não edite nada até o Victor aprovar.**

## O que fica (ideias suas que são melhores que as minhas)

1. **Paredes na altura da cintura (1.2).** Mais simples e mais leve que o "meio corte".
2. **Nenhuma luz nova.** A cor das salas fica só no material da borda e da etiqueta.
3. **Análise no térreo e o fim do mezanino.** Fica mais limpo.
4. **`meta` na Sala de Risco**, junto da Carteira. Faz sentido: ele dá o peso de cada estratégia.
5. **Fases com teste no fim de cada uma, e `?salas` deixando a sala de hoje intacta.**
6. **Um arquivo novo pro layout novo**, em vez de remendar o de 2.778 linhas. Mas veja a correção 7.

## O que está errado (conferido no código)

| # | Na spec | A verdade | O que fazer |
|---|---|---|---|
| 1 | Lazer com `puff.glb`, `snack.glb`, `mesa-pingpong.glb`, `jardim.glb` e `estante.glb` "já em cache" | Esses arquivos **não existem.** Em `public/modelos` só tem `sofa`, `cafe`, `planta`, `mesa` e `portal`. O Tripo tem 5 créditos, ou seja, nenhum modelo novo. | Use os 4 GLBs que existem, mais peças de caixas (como o código já faz com sinuca e puffs). |
| 2 | Agentes `victor` e `chat-manager` | Esses ids não existem no /estado. | O avatar do Victor e a mesa do Gerente são objetos da cena, não agentes. |
| 3 | "A* grade 100×100 (10k células)" | A grade de hoje tem 50×38 = 1.900 células (`OfficeScene.js` linha 2525) e é calculada uma vez só. | Mantenha o A* que já funciona e desvia de móvel. Crescer a grade pra 64×64 continua barato. As paredes das salas já obrigam o caminho a passar pelo corredor. O grafo em estrela pode ficar, mas só pra escolher a sala de destino. |
| 4 | "`gsap` já tem" | O gsap **não está** no `package.json`. | O voo da câmera é feito com uma interpolação simples dentro do `animate()`, sem instalar biblioteca. |
| 5 | Feature flag com `<LegacyOfficeScene />` (componente React) e "tree-shaking remove o código morto" | `createOfficeScene` é uma função JS, não um componente. E uma chave lida na hora da execução não some do pacote. | No `App.jsx`: `const criar = salas ? (await import('./scene/SalasScene')).createSalasScene : createOfficeScene`. Assim, quem não usa `?salas` nem baixa o arquivo novo. |
| 6 | Renomear `OfficeScene.js` para `LegacyOfficeScene.js` | Renomear não traz ganho nenhum e pode quebrar import. | **Não renomeie.** |
| 7 | `SalasOfficeScene.js` com ~800 linhas, feito do zero | Os bonecos, o andar, os balões, o modo dados (/estado), o COMMS LINES, o portal, as telas da Sala de Risco, o dia e noite e as peças do Tripo estão todos dentro do OfficeScene.js. Refazer tudo é duplicar umas 2.000 linhas e dobrar o número de bugs. | **Fase 0 nova:** tirar do OfficeScene.js as funções que servem aos dois layouts (`criarBoneco`, `andar`, `commsLines`, `modoDados`, `pecaTripo`) para `scene/comum.js`, sem mudar o comportamento. O layout de hoje continua idêntico (conferir com print antes e depois). Só então o `SalasScene.js` importa o `comum.js` e cuida só da planta. |
| 8 | Lazer a (±3.5, ±3.5) do centro de uma sala de raio 4.5 | A distância fica 4.95, maior que o raio: o lazer cai **fora do piso**. | Lazer a no máximo 3.0 do centro, ou salas maiores (veja o 9). |
| 9 | Central de raio 4.5 com telão, Victor numa plataforma, cérebro, Head, Nemotron, mesa do Gerente, pista e sinuca | Não cabe. Vai ficar tudo amontoado. | Central com raio 6.5. A pista e a sinuca vão para uma "praça" entre dois corredores, ou saem. As salas satélite ficam com raio 5 e centro a 13 do meio. |
| 10 | Números de desempenho ("~180 draw calls", "FPS 55–60") | São chutes: ninguém mediu. | Na Fase 0, meça de verdade (`renderer.info.render.calls`, `.triangles` e o `?fps`) e anote. |
| 11 | `InstancedMesh` nas mesas, e `m.instanceMatrix = ...` nos modelos | Com 28 mesas não precisa, e mexe no código de cada boneco. Aquela linha nem é código válido. | Só use se o FPS medido ficar abaixo de 30. |
| 12 | `SalaLabel.jsx` (React) **e** etiqueta `Sprite` na cena | São duas soluções pra mesma coisa. | Use só a Sprite com CanvasTexture dentro da cena. Ela acompanha a câmera sozinha. |

## Decidido pelo Victor: o `juiz` fica no Laboratório

Laboratório: hyperopt, livro, juiz. Sala de Risco: risk, carteira, checkers, seguranca, meta.

## Ordem combinada

0. **Separar o comum:** `comum.js` + medições reais. A sala de hoje continua idêntica.
1. **Planta do `?salas`:** pisos, paredes de 1.2, corredores, etiquetas Sprite com contagem real e bonecos nas mesas.
2. **Caminhos:** A* com a grade nova, ida e volta pela central.
3. **Lazer:** os 4 GLBs que existem, mais caixas.
4. **Vida:** o cérebro com números reais e os pulsos do /comms nos corredores.
5. **Câmera:** clique na sala, Esc pra voltar.

Cada fase termina com: build, sala aberta sem erro no console, `?fps` medido e print com e sem `?salas`.
