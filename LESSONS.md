# LESSONS.md — o que o agente aprendeu

Uma linha por tarefa, toda noite. A revisão de domingo resume este arquivo e leva as lições
mais importantes para o `AGENT.md`.

Formato:

`AAAA-MM-DD · item · resultado · o que aconteceu · lição`

- **resultado:** `mergeada`, `reprovada` ou `fila de difíceis`
- **o que aconteceu:** o fato, em uma frase (qual portão reprovou, o que o revisor achou)
- **lição:** o que fazer diferente da próxima vez, de forma concreta

Queda de internet não é lição: é só um evento.

---

<!-- exemplo (apagar quando houver lições reais):
2026-11-20 · P-006 · reprovada · o teste de "outro workspace" passou porque a consulta não filtrava · sempre incluir o filtro de workspace no repositório, nunca no controller
-->
2026-11-20 · P-003 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-012 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-013 · reprovada · revisor reprovou: A agregação e os estados de tela estão implementados e testados, mas o aceite não é cumprido de ponta a ponta. A tela Performance não aparece em nenhum lugar do app. A 'fila de difíceis' é cal · a revisão semanal transforma isto em regra
2026-11-20 · P-013 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-004 · fila de difíceis · comitê não fechou o plano em 2 ciclos · [bloqueia] (openrouter/nvidia/nemotron-3-ultra-550b-a55b:free) Seis decisões de produto críticas estão marcadas como 'pendentes' nos riscos (provedor de auth
2026-11-20 · P-004 · fila de difíceis · comitê não fechou o plano em 2 ciclos · 
2026-11-20 · P-004 · reprovada · testes não passaram depois da implementação · a revisão semanal transforma isto em regra
2026-11-20 · P-004 · reprovada · testes não passaram depois da implementação · a revisão semanal transforma isto em regra
2026-11-20 · P-004 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-014 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-005 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-006 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-007 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-015 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-016 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-017 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-018 · reprovada · revisor reprovou: A implementação cobre o aceite: cartões, R$, unidades, tabela por item com selos e título. A barra lateral já era sticky com 100dvh em components.css. Um teste de aceite não prova a regra do per · a revisão semanal transforma isto em regra
2026-11-20 · P-019 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-010 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-008 · reprovada · revisor reprovou: O contrato da D-004, a validação, o isolamento por workspace e os testes estão corretos e os testes provam o comportamento pedido. Bloqueia por um motivo: o token é cifrado com chaves do Data Prot · a revisão semanal transforma isto em regra
2026-11-20 · P-020 · reprovada · revisor reprovou: O importador cumpre o aceite para repositórios com até 100 PRs abertas. Acima disso, o ETag de uma página só deixa PRs fechadas ou alteradas sem atualização. O diff também cria a configuração · a revisão semanal transforma isto em regra
2026-11-20 · P-020 · reprovada · revisor reprovou: O importador não grava url nem 'atualizada em', que fazem parte do critério de aceite. O teste que cobre esse critério não verifica esses dois campos, por isso passa mesmo com a implementação in · a revisão semanal transforma isto em regra
2026-11-20 · P-021 · reprovada · revisor reprovou: Os quatro estados, o isolamento por workspace e o erro numa PR funcionam no caminho principal. Mas, depois de uma falha temporária do GitHub, o SHA gravado fica desatualizado ou nulo. Aí o caminho d · a revisão semanal transforma isto em regra
2026-11-20 · P-022 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-009 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-20 · P-023 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-21 · P-024 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
2026-11-21 · P-028 · pr aberta · passou nos portões e na revisão (sonnet → opus) · -
