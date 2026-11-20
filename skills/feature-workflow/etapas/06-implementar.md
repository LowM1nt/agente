# Etapa 6 — Implementar (uma parte por vez)

Cada parte roda num contexto novo (subagente, se o harness permitir), no **nível** da parte, lendo
**a cápsula + o ledger** (documentos completos só se a cápsula apontar). **Partes só implementam:
nada de rodar a bateria de testes, E2E ou revisão por parte** — tudo isso é a etapa 7.

1. **Checagem prévia barata:** os arquivos e alvos da cápsula ainda existem e batem? Mudou algo desde
   o plano → PARE e sinalize (plano velho é lacuna de planejamento, não improviso).
2. **Implemente bem:** respeite as invariantes do `projeto.yaml`. Confira o alvo de reuso do mapa.
   - **Segurança na construção:** toda mutação filtra pelo dono/tenant e usa query parametrizada.
     Pergunte: "o que quebra se dois usuários fizerem isso ao mesmo tempo, ou com o id de outro dono?"
   - **Pré-mortem** de cada pedaço: o que pode quebrar, qual invariante posso violar.
   - **Raio de impacto:** antes de editar um arquivo compartilhado, veja quem o chama.
3. **Única exceção de verificação durante as partes:** antes de criar migration, confira o schema real.
4. **Commit no fim da parte**, em todo repo que a parte mudou, adicionando arquivos por caminho
   explícito (nunca configs locais).
5. **Relatório da parte:** `STATUS: PRONTO | BLOQUEADO`, commit, arquivos, notas para as próximas.
   Quem orquestra marca `[x]` no ledger e despacha a próxima. Partes do mesmo repo em sequência.
