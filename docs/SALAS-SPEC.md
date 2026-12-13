# SALAS-SPEC.md — Especificação Técnica: Uma Sala por Grupo (Counter-Proposal)

**Base:** `PROPOSTA-SALAS.md` (rascunho do Claude) + análise do código atual (`OfficeScene.js` 2.778 linhas)
**Regra:** Nemotron pensa, não edita. Victor aprova antes de qualquer `edit`.
**Feature flag:** `?salas` — sem parâmetro, a sala atual continua intacta.

---

## 1. Resumo das Mudanças vs. Proposta Original

| Item | Proposta Original | **Counter-Proposal (esta spec)** |
|------|-------------------|----------------------------------|
| Grupos | 7 salas (inclui `juiz`, `meta` no Laboratório) | **6 satélites + Central** — `juiz` + `meta` vão pra **Sala de Risco** |
| Mezanino | Vira Sala Análise (nível y=2.2) | **Sala Análise no térreo (y=0)** — Victor sobe pra plataforma y=1.5 no centro |
| Paredes | "Meio corte" (shader/clipping) | **Paredes altura 1.2 (cintura)** — performático, dá pra ver de cima |
| Navegação | Grade A* 100×100 (10k cells) | **Navmesh por corredores (grafo 7 nós)** — ordens de magnitude mais leve |
| Luzes | Uma cor por sala (novas luzes) | **Zero luzes novas** — cor só no `MeshBasicMaterial` da borda/etiqueta |
| Lazer | Modelos Tripo por sala | **Clones dos GLBs já em cache** (`sofa.glb`, `cafe.glb`, `planta.glb`, `mesa-pingpong.glb`, `jardim.glb`) |
| Cérebro | Núcleo de luz na Central | **Esfera de partículas no centro da Central** (tamanho = lições + msgs hoje) |
| Pulsos /comms | Novos nos corredores | **Reaproveita "COMMS LINES SYSTEM" (linha ~2124)** estendido sala→centro→sala |

---

## 2. Grupos Finais (ids reais do `/estado`)

| Sala | Agentes (ids) | Cor da borda | Lazer (modelo cache) |
|------|---------------|--------------|----------------------|
| **Central** | `head`, `nemotron`, `victor`, `chat-manager` | teal `#2BB3A3` | Praça comum: pista de dança + sinuca (já existem) |
| **Análise** (N) | `equity`, `macro`, `quant`, `noticias`, `clima` | azul `#4F8CFF` | `sofa.glb` + `cafe.glb` |
| **Robôs** (SE) | `BTC/USDT`, `ETH/USDT`, `BNB/USDT`, `lateral`, `rapida` | laranja `#F7931A` | `puff.glb` + `snack.glb` (novo: puff = caixa baixa; snack = caixa com tampa) |
| **Laboratório** (NE) | `hyperopt`, `livro`, `juiz` ❌, `meta` ❌ | âmbar `#FFB02E` | `mesa-pingpong.glb` |
| **Sala de Risco** (S) | `risk`, `carteira`, `checkers`, `seguranca`, **`juiz` ✅**, **`meta` ✅** | vermelho `#E8434F` | `jardim.glb` (plantas em vasos) |
| **Controle** (SO) | `coach`, `auditor`, `contador` | verde `#2E7D6B` | `sofa.glb` + `estante.glb` (já existe `impressora` perto) |
| **Claude Code** (NO) | `cc1`, `cc2`, `cc3`, `cc4` | terracota `#D97757` | `sofa.glb` + `cafe.glb` |

> **Nota:** `juiz` julga aprovação/reprovação do Hyperopt → pertence à Sala de Risco (onde ficam `checkers`, `seguranca`). `meta` gerencia pesos da carteira → pertence à Sala de Risco (onde fica `carteira`).

---

## 3. Coordenadas Exatas (Three.js units)

### Bounds gerais: X ∈ [-16, 16], Z ∈ [-16, 16] (expandido do atual [-12.5, 12.5] × [-9.5, 9.5])

#### 3.1 Salas (cilindros achatados, raio 4.5, altura parede 1.2)

| Sala | Centro (x, z) | Raio | y-base | y-topo | Borda (MeshBasicMaterial) |
|------|---------------|------|--------|--------|---------------------------|
| **Central** | (0, 0) | 4.5 | 0 | 1.2 | teal `#2BB3A3`, opacity 0.35 |
| **Análise** | (0, -11) | 4.5 | 0 | 1.2 | azul `#4F8CFF`, opacity 0.35 |
| **Robôs** | (9.5, 5.5) | 4.5 | 0 | 1.2 | laranja `#F7931A`, opacity 0.35 |
| **Laboratório** | (9.5, -5.5) | 4.5 | 0 | 1.2 | âmbar `#FFB02E`, opacity 0.35 |
| **Sala de Risco** | (0, 11) | 4.5 | 0 | 1.2 | vermelho `#E8434F`, opacity 0.35 |
| **Controle** | (-9.5, 5.5) | 4.5 | 0 | 1.2 | verde `#2E7D6B`, opacity 0.35 |
| **Claude Code** | (-9.5, -5.5) | 4.5 | 0 | 1.2 | terracota `#D97757`, opacity 0.35 |

#### 3.2 Corredores (retângulos, largura 2.5, altura 1.2)

| De → Para | Centro do corredor | Dimensões (w × h) | Rotação |
|-----------|-------------------|-------------------|---------|
| Central → Análise | (0, -5.5) | 2.5 × 11 | 0° (along Z) |
| Central → Robôs | (4.75, 2.75) | 2.5 × 11.2 | ~30° |
| Central → Laboratório | (4.75, -2.75) | 2.5 × 11.2 | ~-30° |
| Central → Sala de Risco | (0, 5.5) | 2.5 × 11 | 0° |
| Central → Controle | (-4.75, 2.75) | 2.5 × 11.2 | ~150° |
| Central → Claude Code | (-4.75, -2.75) | 2.5 × 11.2 | ~-150° |

**Material do corredor:** `MeshLambertMaterial({ color: 0xF7F9F8 })` — papel, sem borda colorida.

#### 3.3 Mesas por sala (posicionamento radial, viradas pro centro da sala)

```javascript
// Função genérica: mesa ao longo do perímetro, olhando pra centro da sala
function mesaNaSala(salaCentro, raioSala, indice, total, offsetAngulo = 0) {
  const angulo = (indice / total) * Math.PI * 2 + offsetAngulo;
  const r = raioSala * 0.65; // 65% do raio = margem pra andar
  return {
    x: salaCentro.x + Math.cos(angulo) * r,
    z: salaCentro.z + Math.sin(angulo) * r,
    y: 0,
    rotY: angulo + Math.PI // vira pro centro
  };
}
```

**Quantidade de mesas por sala** = número de agentes da sala (tabela §2).

#### 3.4 Lazer (um canto por sala, fora do raio das mesas)

| Sala | Modelo | Posição relativa ao centro da sala | Rotação |
|------|--------|-----------------------------------|---------|
| Central | (usa pista/sinuca existentes) | — | — |
| Análise | `sofa.glb` + `cafe.glb` | `x: +3.5, z: +3.5` | `rotY: -Math.PI/4` |
| Robôs | `puff.glb` (4 clones) + `snack.glb` | `x: -3.5, z: -3.5` | `rotY: Math.PI/4` |
| Laboratório | `mesa-pingpong.glb` | `x: +3.5, z: -3.5` | `rotY: 0` |
| Sala de Risco | `jardim.glb` (3 vasos) | `x: -3.5, z: +3.5` | `rotY: 0` |
| Controle | `sofa.glb` + `estante.glb` | `x: +3.5, z: +3.5` | `rotY: -Math.PI/4` |
| Claude Code | `sofa.glb` + `cafe.glb` | `x: -3.5, z: -3.5` | `rotY: Math.PI/4` |

#### 3.5 Elementos especiais

| Elemento | Posição | Notas |
|----------|---------|-------|
| **Victor (avatar)** | (0, 1.5) — plataforma circular r=0.8, y=1.5 | No centro da Central, olhando 360° (rotação lenta) |
| **Portal Hyperopt** | Centro do Laboratório (9.5, -5.5, y=1.8) | Move da posição atual (5.4, -3.2) |
| **Cérebro (partículas)** | (0, 2.5) — acima da Central | Esfera de ~200 partículas, raio proporcional a `licoes.length + commsHoje` |
| **Etiquetas das salas** | Centro de cada sala, y = 5.5 | `Sprite` com CanvasTexture, texto: `"Nome · N agentes · M operando"` |
| **Telao principal** | Parede -Z da Central (x=0, z=-4.5, y=2) | Mantém o telão atual, virado pra dentro |

---

## 4. Navmesh (substitui A* grade 10k)

### Grafo de navegação (7 nós + 6 arestas)

```
Nós (centros das salas + centro dos corredores):
  0: Central (0, 0)
  1: Análise (0, -11)
  2: Robôs (9.5, 5.5)
  3: Laboratório (9.5, -5.5)
  4: Sala de Risco (0, 11)
  5: Controle (-9.5, 5.5)
  6: Claude Code (-9.5, -5.5)

Arestas (corredores, peso = distância euclidiana):
  0↔1, 0↔2, 0↔3, 0↔4, 0↔5, 0↔6
```

### Algoritmo (Dijkstra simplificado — 7 nós = instantâneo)

```javascript
const navNodes = [
  {id: 'central', x: 0, z: 0, adj: ['analise','robos','lab','risco','controle','cc']},
  {id: 'analise', x: 0, z: -11, adj: ['central']},
  {id: 'robos',   x: 9.5, z: 5.5, adj: ['central']},
  {id: 'lab',     x: 9.5, z: -5.5, adj: ['central']},
  {id: 'risco',   x: 0, z: 11, adj: ['central']},
  {id: 'controle',x: -9.5, z: 5.5, adj: ['central']},
  {id: 'cc',      x: -9.5, z: -5.5, adj: ['central']},
];

function findPath(startSala, endSala) {
  // Sempre passa pela central (estrela) — 2 hops no máx
  if (startSala === endSala) return [startSala];
  if (startSala === 'central' || endSala === 'central') return [startSala, endSala];
  return [startSala, 'central', endSala];
}
```

### Movimento do agente

1. **Dentro da sala** → linha reta até borda do corredor (A* local 2D simples, grade 20×20 só na sala)
2. **No corredor** → segue centro do corredor (linha reta)
3. **Na Central** → linha reta até destino (mesa ou outro corredor)

**Cache:** `agent.pathCache[key]` onde `key = `${salaAtual}->${salaAlvo}`` — recalcula só se alvo muda.

---

## 5. Feature Flag `?salas`

```javascript
// No topo de OfficeScene.js (ou no App.jsx antes de montar)
const USE_SALAS = new URLSearchParams(window.location.search).has('salas');

if (!USE_SALAS) {
  // Renderiza layout LEGADO (código atual intacto)
  return <LegacyOfficeScene />;
}

// Renderiza NOVO layout
return <SalasOfficeScene />;
```

**Arquivos tocados:**
- `App.jsx` — wrapper da feature flag
- `OfficeScene.js` → renomeia pra `LegacyOfficeScene.js` (não mexe)
- `SalasOfficeScene.js` — **novo arquivo** com toda a lógica das salas

---

## 6. Fases de Implementação (cada uma com gate de qualidade)

| Fase | Entregável | Arquivos | Gate (`npx vite build` + `?fps` + console) |
|------|------------|----------|--------------------------------------------|
| **0** | Feature flag + `SalasOfficeScene.js` esqueleto | `App.jsx`, `SalasOfficeScene.js` | Build ✓, sem `?salas` = legado perfeito, com `?salas` = vazio mas sem erro |
| **1** | **Planta**: pisos, bordas, corredores, etiquetas, mesas nas posições novas | `SalasOfficeScene.js` | Build ✓, `?fps` ≥ 30, 28 agentes nas mesas certas, labels das salas com contagem real do `/estado`, HUD visível |
| **2** | **Navmesh + navegação**: agentes andam sala↔corredor↔central pra "reunião" | `SalasOfficeScene.js` (função `findPath`, `moveAgentAlongPath`) | Agentes vão pra Central quando `estado==='reuniao'` e voltam, sem travar, `?fps` ≥ 30 |
| **3** | **Lazer**: clones dos GLBs em cache, um canto por sala | `SalasOfficeScene.js` (carrega `sofa.glb`, `cafe.glb`, `planta.glb`, `mesa-pingpong.glb`, `jardim.glb`, `puff.glb`, `snack.glb`, `estante.glb` uma vez, clona) | Modelos aparecem, memória estável (heap snapshot), sem novo `fetch`, `?fps` ≥ 30 |
| **4** | **Cérebro + pulsos /comms**: partículas no centro + linhas animadas nos corredores | `SalasOfficeScene.js` (reaproveita `portalParticles` + `COMMS LINES SYSTEM`) | Números reais (`licoes.length`, `commsHoje`), pulso visível quando `/comms` chega, `?fps` ≥ 30 |
| **5** | **Câmera**: clique na etiqueta → voa pra sala, Esc → visão geral | `SalasOfficeScene.js` (GSAP tween `camera.position` + `controls.target`, desabilita `OrbitControls` durante voo) | Fluido 60fps, Esc volta pra isométrica fixa, sem conflitos |

---

## 7. Estimativa de Performance (MacBook Air M1/M2)

| Métrica | Atual (legado) | Salas (estimado) | Orçamento |
|---------|----------------|------------------|-----------|
| **Draw calls** | ~180 | ~280 (+55%) | < 400 |
| **Triângulos** | ~45k | ~85k (+89%) | < 150k |
| **Meshes** | ~220 | ~380 (+73%) | < 500 |
| **Luzes** | 8 | 8 (zero novas) | 8 |
| **Texturas** | 12 | 12 (modelos clonados) | 16 |
| **Heap JS** | ~45 MB | ~55 MB | < 100 MB |
| **FPS (idle)** | 55–60 | 45–55 | ≥ 30 |
| **FPS (28 agentes andando)** | 40–45 | 35–40 | ≥ 30 |

**Otimizações obrigatórias na Fase 1:**
- `InstancedMesh` pras mesas/cadeiras (28 instâncias → 1 draw call cada)
- `frustumCulled = true` em tudo (padrão)
- `MeshBasicMaterial` nas bordas/etiquetas (sem lighting)
- Modelos Tripo: `scene.traverse(m => { m.frustumCulled = true; if (m.isMesh) m.instanceMatrix = ... })`

---

## 8. Riscos e Mitigações (resumo)

| Risco | Prob. | Impacto | Mitigação |
|-------|-------|---------|-----------|
| FPS < 30 no MacBook Air | Média | Alto | InstancedMesh, zero luzes novas, navmesh leve, medir `?fps` a cada fase |
| Navmesh trava agentes nos cantos | Baixa | Médio | Corredores com `width=2.5` > agente (0.6), waypoints no centro do corredor |
| Victor "sumiu" do mezanino | Certa | Baixo | Plataforma y=1.5 no centro da Central, badge dourado, label "VICTOR · Dono" |
| Portal Hyperopt não aparece no Laboratório | Baixa | Baixo | Mover coordenada na Fase 1, teste visual imediato |
| Etiquetas das salas sobrepõem HUD | Baixa | Médio | y=5.5 (acima do teto 1.2), HUD em y=RODAPE+12=48px screen space |
| `?salas` quebra build de produção | Baixa | Alto | Feature flag no `App.jsx` (React), não no Three.js — tree-shaking remove código morto |

---

## 9. Arquivos a Criar/Modificar

### Novos
- `ai-office/src/scene/SalasOfficeScene.js` — ~800 linhas (só o novo layout)
- `ai-office/src/components/SalaLabel.jsx` — etiqueta flutuante reutilizável
- `ai-office/src/utils/navmesh.js` — grafo + pathfinding (50 linhas)

### Modificados
- `ai-office/src/App.jsx` — feature flag `?salas` + import condicional
- `ai-office/src/tema.js` — adicionar `SALA_CORES`, `SALA_LAZER_MAP`
- `package.json` — garantir `gsap` (já tem) pra câmera

### Não mexer (legado preservado)
- `ai-office/src/scene/OfficeScene.js` → renomear pra `LegacyOfficeScene.js` na Fase 0

---

## 10. Próximo Passo (aguardando aprovação do Victor)

Se aprovado, gero:
1. `SalasOfficeScene.js` esqueleto (Fase 0) — feature flag + planta vazia
2. `navmesh.js` utilitário
3. `SalaLabel.jsx` componente

Daí o Victor testa `?salas` e, se tudo limpo, autoriza Fase 1 (planta completa).

---

**Fim da spec.** Qualquer ajuste, me avisa antes de eu escrever código.