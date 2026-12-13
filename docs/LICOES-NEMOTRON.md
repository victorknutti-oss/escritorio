# Erros que o Claude corrigiu no seu código (10/12)

Leia antes do próximo pedido. Os mesmos tipos de erro se repetiram várias vezes. As regras do fim evitam quase todos.

## 1. Erros que derrubaram a sala (tela branca)

| Onde | O que aconteceu | Como ficou |
|---|---|---|
| `escritorio.py` | `exec(open("ciclo.py").read())` para ler o TRAITS. O ciclo.py importa o escritorio, então o servidor nem ligava (`no attribute 'PASTA'`). Pior: podia rodar o ciclo inteiro só por abrir a sala. | Lê só o dicionário com `ast.parse` + `ast.literal_eval`. **Nunca use exec/eval em arquivo do projeto.** |
| `App.jsx` | Os imports de Header, Legend e Ticker sumiram, mas o JSX continuou usando os três: `Header is not defined`. | Imports de volta. |
| `App.jsx` | Usou `T.` (cores do tema) sem importar `T`. A faixa "offline" quebrava a tela justo quando o servidor caía. | `import { T, RODAPE } from './tema'`. |
| `OfficeScene.js` | `let livroPulsePhase` declarado depois de `animate()`, que já usava a variável: `Cannot access before initialization`. | Declaração movida pra antes. |
| `App.jsx` | `ultimaConexao.current` num valor de `useState` (`.current` só existe em `useRef`). | `setUltimaConexao(u => u \|\| new Date())`. |

## 2. Dados inventados: o código lia campos que não existem

| Onde | O erro | Certo |
|---|---|---|
| Header | Usava `modo_simulacao`, que o /estado não tem. Também mostrava a hora da conexão como se fosse a "última análise da IA". | `fonte === 'freqtrade'`, e um campo novo `ultima_analise_ia` no servidor. |
| Ticker | Contava robôs e alertas com campos errados e sempre dava "0 robôs, 0 alertas". | Conta pelo `estado` dos agentes, `ejetado`, mensagens CORRELACAO_ALTA e vetos dos Checkers. |
| CommsPanel | Escrevia "Checkers reprovou" sempre, até quando aprovou. A correlação aparecia como "pares". | Lê o payload real: `estatistico_aprovado`, `overfit_aprovado`, `pares_alta[{par1,par2,correlacao}]`. |
| tema.js | Usava a chave `risco`, mas o id do agente é `risk`, então ficava sem cor e sem nome. | `risk`. |
| ciclo.py | Tratou o walkforward.json como dicionário com `lucro_fora`, mas ele é uma **lista** de janelas com `lucro`. Resultado: sempre "0 janelas com lucro". Também usou o truque `'ler' in dir()`. | Lê a lista e conta `lucro > 0`. |
| ciclo.py | `nota_auditor` fixo em "N/A", e livro.py e meta.py nunca eram chamados no ciclo. | Lê a nota do auditor e chama os dois módulos uma vez por ciclo. |
| meta.py | Estratégia **sem dados** recebia peso 1.0, ou seja, tanto quanto uma com bons resultados. | `peso_bruto: 0` quando não há dados. |

## 3. Tela: peças uma em cima da outra, ou ilegíveis

- **Faixa de cotações:** ficava em `bottom: RODAPE` e cobria os botões. O certo é `bottom: 0` com altura `RODAPE`.
- **Legend ("Quem é quem"):** centralizada, por cima do HUD. Foi pra esquerda.
- **Chat:** `right: 16` cobria os botões ✉ e i. Ficou `right: 128`.
- **"COTAÇÃO PARADA":** nunca aparecia, porque a tela só redesenhava quando chegava dado novo. Agora tem um tique de 5 s. Também estava com texto branco em fundo claro.
- **AgentFicha:** cores neon (`#3DDC84`, `#FF5C8A`) em fundo claro não dão pra ler. Ficou `#0a7a4a` e `#b3261e`. O pedido de Esc fechar e de mostrar as últimas mensagens não tinha sido feito.
- **Pulso do livro:** devia ser de 3 s, mas a conta dava uns 19 s. Correto: `elapsed * 2π / 3`.

## 4. Regras para não repetir

1. **Antes de usar um campo, veja o dado real:** `curl -s localhost:8770/estado | python3 -m json.tool` e `cat ciclo/<arquivo>.json`. Nunca adivinhe nome nem formato.
2. **Depois de mexer, rode `npx vite build` e abra a sala.** O build passar não basta: abra o console do navegador e confira que não tem erro vermelho.
3. **Ao apagar ou renomear algo, procure todos os lugares que usam:** `grep -rn "Nome" src`.
4. **Variável de `animate()` e de funções chamadas cedo:** declare no topo do arquivo.
5. **Nunca use `exec`/`eval` para ler outro arquivo do projeto.** Use `json` ou `ast.literal_eval`.
6. **Peça nova na tela:** confira se ela cobre outra (HUD, botões, faixa) em 1440×900.
7. **Fundo claro pede cor escura no texto.** Nada de neon nem branco.
8. **Sem dado = zero ou "—"**, nunca um valor que pareça bom.
9. **Diga "pronto" só depois de testar.** Se não deu pra testar, escreva o que ficou sem testar.
10. **Mover código = recortar e colar, não reescrever.** Na fase 0A o `buildChar` foi reescrito de memória para o `comum.js`: os bonecos perderam olhos, crachá, a escala 1.25 e a pose sentada certa, e ganharam parâmetros (`office`, `M`) que não usavam. Copie o bloco igual e confira com `diff` que só mudou o lugar.
11. **Mudou a assinatura de uma função? Mude todas as chamadas.** Na 0B, `drawClock`, `desenhaPrevisao`, `desenhaTelao` etc. ganharam parâmetros novos, mas as chamadas no OfficeScene continuaram sem eles: o build passou e a sala travaria ao rodar. Build passar não prova nada; `grep -n "nomeDaFuncao(" src -r` e abrir a sala, sim. A 0B foi desfeita (cópias quebradas em backups/*-0B-quebrado).
12. **"Checagem rápida" não pode chamar o modelo.** No mensageiro, o `health_check()` dizia "ping rápido", mas abria uma conversa nova com o Nemotron/Codex (sem a sessão fixa) a cada consulta periódica: gastava limite à toa, dava falso "morto" com 10 s e nem testava a sessão certa. O Claude removeu. Regra: checar saúde = coisa barata (processo existe, porta responde); se não houver jeito barato, só trate o erro de quem já chama.
16. **Backup antes de mexer, não depois.** Os arquivos `*-antes-revisao` do mensageiro são iguais à versão final: foram copiados depois das mudanças e não servem pra voltar atrás.
13. **Notificação nativa: trate falha como dado, não exceção.** `notify_native()` lançava `OSError` se `osascript` falhasse (sem permissão, DND, etc.). Agora retorna `(bool, str)` e o chamador grava `noticeDetail` no ticket. O painel mostra o motivo; o fluxo não quebra. Regra: I/O externo sempre retorna status, nunca explode.
14. **Modo `synchronous` / "Trabalhar antigo": remova, não comente.** Código morto (cópias, limite 120 KB, `synchronous=True`) confundia o fluxo e o teste. Apagou-se tudo; o teste mock (`test_loop.py`) cobre o loop sem CLIs. Regra: código que não roda em produção não fica no repositório.
15. **Revisão completa = diff + grep + teste real + lição.** Antes de dizer "pronto": (a) `diff backup atual` em tudo que mudou; (b) `grep -rn "funcao_nova\|param_novo" .` pra achar chamadas esquecidas; (c) roda o servidor e testa o fluxo real (chat → aprovação → handoff → retorno); (d) anota lição aqui. O "build passa" sozinho não basta.
17. **`forEach(funcao)` passa (item, posição, lista).** Na 0B, `screenData.forEach(drawScreen)` com `drawScreen(s, frame, rng)` recebia a posição como `frame`: as telas dos monitores parariam. Com parâmetro novo, chame `forEach(s=>funcao(s, frame))`. E não crie parâmetro que a função não usa (`rng`).
18. **Teste de verdade = `./ferramentas/checa.sh`.** Em 10/12, cinco entregas disseram "feito" ou "testado" e a tela abria em branco. O comando faz o build, abre o Prédio sem janela, lista os erros do console e salva um print. Cole a saída com `OK predio` e confirme o Pronto-Nemo de Design.
19. **Reusou função do `comum.js`? Monte o objeto com os MESMOS nomes de campo que ela lê.** Na fase 1, `telaPrev` tinha `canvas/tex`, mas `desenhaPrevisao` lê `.c/.t`, e faltava `lctx/lTex` nos bonecos: "Sem conexão" na tela. Antes de chamar, abra a função e veja cada `obj.campo`.
20. **Antes de usar um nome, prove que ele existe antes da linha:** `grep -n "nome" arquivo`. Na fase 3, `lazerSala` nunca foi criado (tela branca), o mesmo erro do `desks`.
21. **Ao mover lógica, leve TUDO, inclusive quem zera o cache.** Na 0E, `proximo()` perdeu o `ad.state` da chave e o `ad.pathKey=null` parou de funcionar: os bonecos não recalculavam o caminho.
22. **Otimização que quebra não vale.** O merge de meshes na fase 2 copiava `Float32Array` na mão e deu tela branca. Use `mergeGeometries` do three ou não faça.
23. **Planta nova: apague o que era da planta velha.** A "Sala de Risco" antiga ficou dentro da Central e virou anéis no meio da tela. Ao mudar o layout, procure (grep) cada sala/objeto antigo e tire o que já tem lugar novo.
24. **Geometria juntada (merge) precisa da posição de cada peça.** Paredes e anéis das salas foram criados em (0,0) e todos caíram empilhados na Central. Use `position.set(sala.x, y, sala.z)` antes do merge.
25. **Não mexa no que o pedido disse para não mexer.** Na câmera, o pedido era não tocar no clique das salas e `focusCameraOnRoom` foi alterada. Se precisar mudar, pergunte ou avise na resposta.
26. **Código criado e não usado é bug, não sobra.** O lote do Design criou 11 InstancedMesh para bonecos e nunca chamou `buildCharInstanced`: as peças ficaram empilhadas em (0,0,0) e gastaram 11 draw calls. Se não vai usar, apague; se vai, prove com grep que é chamado.
27. **Fechou a cena, desliga tudo.** `requestAnimationFrame` sem `cancelAnimationFrame` e listener de `resize` sem `removeEventListener` continuam rodando depois do `destroy`. Guarde o id e remova cada listener no `destroy`/`dispose`. Um listener por evento, não dois.
28. **Nada de `new` dentro do loop de animação.** `new THREE.Color(...)` a cada quadro gasta memória à toa. Crie fora do loop e reutilize.
29. **Rótulo: canvas e sprite com a mesma proporção.** Canvas 512x64 (8:1) num sprite 6x1,5 (4:1) espreme o texto. Fonte de pelo menos 40px.
30. **"Pronto" só com o Pronto-Nemo dizendo PRONTO.** No prédio, o FPS veio como "estimado" e depois "já exposto", mas a cena nem criava o `window.__fps`. Rode `./ferramentas/pronto-nemo.sh`, cole a saída inteira e só diga pronto se aparecer `PRONTO`. Se aparecer `NÃO PRONTO`, conserte e rode de novo.

31. **Otimização de boneco tem dois testes.** Em Salas, simplificar todos os bonecos reduziu a vista geral para 174 draw calls, mas o modelo leve não tinha braços para animar. Após devolver o boneco detalhado aos caminhantes, a medição voltou a 504. Confira os gestos exigidos e meça draw calls na mesma vista e com dados comparáveis antes de aceitar a otimização.
32. **Retomada após 429 seguido de interrupção.** O OpenCode encerrou a rodada do Nemo 1 como `aborted` e registrou o 429 apenas nos eventos de nova tentativa. Confira se o último evento de tentativa pertence à mesma sessão e mensagem que o banco marcou como interrompida. Na verificação do vigia, simule tanto essa sequência quanto um 429 de uma mensagem antiga.
33. **Evidência de skill pode vir em Markdown.** O relatório do Nemo 1 trouxe a chamada concluída e a evidência com o rótulo em negrito. O verificador devolveu a mesma entrega três vezes porque aceitava só texto plano. Ao revisar o verificador, teste o relatório real com lista e negrito e confirme que ele ainda rejeita evidência vazia e skill sem chamada concluída.

- **Servidor do Prédio sem janela e com retomada.** Se a porta 8770 parar de responder, confira o serviço `local.escritorio.predio` e `escritorio.log`. O serviço `ferramentas/local.escritorio.predio.plist` reinicia o servidor na sessão do Mac. Para checar a retomada, use uma cópia do serviço com outro nome e porta e confirme PID novo e HTTP 200. Faça testes do agente em porta isolada e encerre somente o processo de teste.
