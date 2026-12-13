# Equipe do Escritório: quem faz o quê

Em 11/12, o Victor deixou todo o Trading em simulação com o Nemo 1, incluindo altcoins, freios, laboratório e operação. O Nemo 4 cuida do Prédio. O Gerente conduz as filas e aciona o Codex nos bloqueios que precisar escalar. O Nemo 2 executor faz verificações consultivas de só leitura com seu modelo gratuito.

## Victor: o dono
- Decide o que é grande: o visual (fase 1 das salas em diante), qualquer coisa no Freqtrade, apagar coisa, gastar dinheiro.
- Aprova ou recusa os pedidos na conversa "Aprovações".
- Acompanha pelo DIARIO-EQUIPE.md e pelo chat. Não precisa conferir código.

## Codex: o maestro (controle e Mega Casa)
- Desde 11/12 ("full Nemotron") o Codex sai do loop de revisão do dia a dia. Entra só quando é necessário.
- Função principal: o chat das IAs e o controle dos agentes (ligar, parar, orquestrar) e coordenar entre os projetos da **Mega Casa** (escritório, cortes-jon, cortes-coringa, jarvis).
- Usa o limite do plano do ChatGPT com parcimônia: o volume fica com o Nemotron, a revisão com o Claude.

## Nemotron: o pedreiro
- Pega o volume: código longo, tarefas repetitivas, primeiras versões, pesquisa e ideias.
- Tokens quase ilimitados, mas erra na execução: nada dele vale sem a revisão do Claude.
- Antes de começar, lê LICOES-NEMOTRON.md. Recebe a lista inteira e divide sozinho em passos (fáceis primeiro), com backup e `./ferramentas/checa.sh` em cada passo.
- Mexe só dentro de ~/projetos/escritorio.

## Claude: o revisor
- Revisor principal do loop: o Nemotron termina uma parte e manda pro Claude, que analisa (COMO-REVISAR.md) e devolve a lista do que corrigir; o Nemotron corrige.
- Decide arquitetura difícil e dá a palavra final em coisa arriscada.
- Usa o limite do Victor: uma chamada por parte terminada, nunca no meio do trabalho nem pra conversa.

## Regras pra todos
- Simulação sempre: dry_run ligado, nenhuma ordem real, nenhuma recomendação de investimento.
- Ninguém lê nem mostra chave, senha ou token.
- Backup antes de editar; apagar só pela Lixeira.
- Dois agentes nunca editam o mesmo arquivo ao mesmo tempo.
- Nunca dizer "fiz" sem ter testado. O que ficou sem testar, escrever.
- Cada passo vai pro DIARIO-EQUIPE.md: data, quem, o que fez, o que errou.

## Como o trabalho anda
Victor manda a lista pro Nemotron → Nemotron divide e faz tudo, testando cada passo → Claude revisa no fim e devolve uma lista de correções → Nemotron corrige → commit → Victor decide o próximo passo. O Codex entra só quando é necessário (controle das IAs, Mega Casa).

## Chamando o Claude pra revisar
- O Nemotron não dá código do escritório como pronto sozinho: ao terminar cada parte, chama o Claude pra revisar.
- **Antes de chamar, roda `./ferramentas/impacto.sh` e cola a saída junto.** Ela mostra o diff, quem usa o que mudou (pega o erro da lição 11) e o que o ruff achou. Assim o Claude revisa um pacotinho em vez de reler o projeto — gasta muito menos limite do Victor.
- Como chamar (o Claude lê os arquivos, mas não edita por esse canal):
  `cd ~/projetos/escritorio && claude -p "[Nemotron] Codex sem limite. Revise a parte X: arquivos mudados <lista>, backup em backups/<nome>, build <passou/falhou>, o que ficou sem testar <...>"`
- Uma chamada por parte terminada, nunca no meio do trabalho, nem pra conversa: cada chamada gasta o limite do Victor.
- Coisa que não mexe em código (ideias, rascunhos, pesquisa) não precisa de revisão: anota no diário e o Codex olha quando voltar.
- Quando o Codex voltar, ele lê o diário e confere o que o Claude aprovou.

## Trabalhando em várias áreas (PARTES.md)
- **Avisar antes de mexer:** antes de começar, anote no DIARIO-EQUIPE.md "<quem> mexendo em <arquivo> (<área>)". Ao terminar, "liberado: <arquivo>". Antes de começar, confira se ninguém está com o mesmo arquivo.
- **Arquivos compartilhados** (um por vez, sempre com aviso): escritorio.py, comms.py, ai-office/src/scene/OfficeScene.js e comum.js.
- **Uma sessão do Nemotron por área:** no OpenCode, uma conversa nova para cada área. Não misturar áreas na mesma sessão.
- **Commit no git ao fim de cada parte**, com a área no começo da mensagem (ex.: "Risco: limite da carteira").
- **Mudou um campo do /estado?** Avise no diário: a sala 3D lê esses campos.
- No máximo duas áreas ao mesmo tempo.

## Loop de revisão (Victor, 11/12 — full Nemotron)
1. Nemotron faz a parte + teste.
2. Manda pro Claude. O Claude revisa e devolve a lista de correções.
3. Nemotron corrige → relatório → o Claude confere.
4. Aprovou → commit → segue pra próxima parte (só para no que é decisão do Victor).
5. O Codex só entra se o Victor pedir, pro controle das IAs ou pra coordenar a Mega Casa.

## Quando o Claude ficar sem limite (Victor, 10/12)
- O Codex assume sozinho: supervisiona o Nemotron, revisa, roda `./ferramentas/checa.sh`, faz o commit e manda a próxima parte.
- O que iria pro Claude (erro 2x ou parte delicada): o Codex mesmo diz ao Nemotron o que fazer; se for decisão grande, espera o Victor.
- Só quando AGENTS.md, EQUIPE.md ou LICOES-NEMOTRON.md mudarem, a próxima mensagem pro Nemotron começa com "releia <arquivo> (parte X)". Fora isso, não precisa.

## Quando o Claude E o Codex ficarem sem limite (Victor, 11/12)
- O Nemotron segue sozinho só com o que já estava programado pra ele (o lote da área). Nada novo e nada de decisão grande: isso espera o Victor.
- Antes de dar uma parte como pronta, ele revisa o próprio código **pelo menos 3 vezes** (COMO-REVISAR.md + LICOES-NEMOTRON.md + `./ferramentas/checa.sh` + print). Anota no DIARIO-EQUIPE.md as 3 revisões e o que achou em cada uma.
- Backup antes, dry_run sempre, nunca chave/senha. Quando o Codex ou o Claude voltar, revisa o que ele fez sozinho.

## Mudou regra da equipe? Avise os dois (Victor, 11/12)
- Quem mudar regra no EQUIPE.md, AGENTS.md ou LICOES-NEMOTRON.md avisa o Codex E o Nemotron na hora, e anota no diário.

## Lote único (Victor, 10/12 22:20) — vale pro Claude e pro Codex
- Quem manda (Claude ou Codex) entrega ao Nemotron, numa mensagem só, a lista INTEIRA do que falta (num .md da área, ex.: `areas/design-falta.md`).
- O Nemotron divide sozinho: fáceis primeiro, difíceis depois. Em cada passo: backup + `./ferramentas/checa.sh` + olhar o print. Cada um dos quatro avisa o Codex ao fechar o lote ou ficar bloqueado. Registre `Nemo N → Codex` no diário com status, prova do teste e pendência. Acione o canal direto se precisar da intervenção do revisor.
- **Retomada:** ao receber um aviso, o Codex confere a evidência e devolve a próxima correção ou pendência quando o chat e os arquivos estiverem livres. A dupla continua os itens independentes da fila enquanto aguarda revisão.
- Quem revisa (Codex; Claude se o Codex estiver sem limite) olha tudo de uma vez e devolve UMA lista de correções. Segue o loop: errou 2x ou é delicado → Claude diz o que fazer → Nemotron corrige → revisão → commit.
- **Relatório ao Victor (vale pro Claude e pro Codex):** não contar os erros do Nemotron nem o vai-e-vem da revisão. Só avisar quando você mesmo mudou algo, ou quando precisa de decisão dele.
- **Sessão fixa do Codex (terminal, aba "Codex" do app Claude):** `01a262be-d4fe-7950-a804-4ec26f192754`. Mandar sempre nela, pra o Victor acompanhar no app: `codex exec resume 01a262be-d4fe-7950-a804-4ec26f192754 "[Claude] mensagem"` (de ~/projetos/escritorio).
