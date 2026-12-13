# Como revisar (o trabalho do Claude, para quem assumir)

Quem revisa: o Codex ou o Claude. Quem faz: o Nemotron (OpenCode). O Victor decide o que é grande.

## Revisão a partir do relatório

1. Peça por item uma linha com o pedido da fila, o arquivo e a linha que o atendem, a evidência do teste e as skills aplicadas. Para falha, basta arquivo/linha, saída relevante e como reproduzir. Item parcial ou sem evidência fica em aberto.
2. Abra primeiro o diff desde o backup e os trechos apontados. Mudança de assinatura exige conferir todas as chamadas. Se só moveu código, confira que levou a lógica e seus efeitos junto. Campo novo exige conferir o payload real e testar a ausência de dado.
3. Confira a saída do Pronto-Nemo da área e o código de saída. `PRONTO` é confirmação dos testes que rodaram. A revisão ainda compara cada entrega com a fila. Falha ou checagem pulada fica no relatório.
4. Devolva um lote curto por Nemotron. Para erro repetido, indique qual saída ou teste vai provar a correção na volta. Se existir uma checagem capaz de detectar a regressão, prefira reaproveitá-la a acrescentar outra regra à lista de lições.

### Design

- Tela branca ou função movida (lições 2, 11, 19 e 20). Exija build e abertura de `/?predio` com o `checa.sh`, sem erro novo no console. Confira o print e exercite o caminho afetado no Prédio. Para comparar a câmera, use `window.__cam(0,0,9,0.8)` onde estiver disponível.
- Otimização e telemetria (lições 26–30). Exija a saída do medidor na vista geral do Prédio, com limite de 150 draw calls. Se mudaram `vite.config.js`, o medidor ou as checagens, confira o diff antes de aceitar os números. Em mudanças de `destroy`/câmera, monte, saia e reabra a cena para conferir a limpeza.
- Skills. Confira `impeccable` e `taste-skill` nos itens visuais e quais regras apareceram no resultado.

### Trading

- Decisões fixas. Exija resposta válida, inválida e atrasada, com o motivo registrado. Compare as operações da base antes/depois e confirme que o registro não alterou a operação.
- Estratégias experimentais. Exija backtests comparáveis, checagem de lookahead para o Chronos e consumo medido no Mac para o FreqAI. Se data, dados, configuração ou comandos diferirem, registre o que ficou sem comparação. O Pronto-Nemo 2 não roda esses backtests. Sua checagem direta de `dry_run` cobre `config.json` e `config_rapidas.json`; confirme também a configuração efetiva do experimento, sem abrir arquivos com credenciais.

## Nunca
- dry_run sempre true no Freqtrade; nada de ordem real.
- Não ler nem mostrar chaves (~/.config/nvidia/agent.env).
- Backup antes de editar. Apagar só via Lixeira (`trash`).
- Dois agentes nunca editam o mesmo arquivo ao mesmo tempo.

## Onde estamos (10/12/2026)
- Reorganização em salas: REVISAO-SALAS-SPEC.md (fases 0 a 5). Fase 0 = só organizar o código, nada visível.
- 0A feita e revisada (scene/comum.js). 0B (mover as funções de desenho) foi desfeita por erro, ver regra 11; refazer passando os parâmetros em TODAS as chamadas, ou deixar essas funções no OfficeScene. Parar antes da Fase 1 (visual) pro Victor decidir.
- Depois: fila do PEDIDO-OPENCODE.md (N1 → L → P2 → N2–N5 → K → M → G). G = PEDIDO-GERENTE.md, bom pro Codex.
