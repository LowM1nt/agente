# Etapa 4 — PRD, SPEC e PLAN

Em `docs_features` do `projeto.yaml`. Construa **perguntando, não despejando**: cada decisão é
apresentada em duas camadas e a pessoa confirma.

- **PRD.md** — problema, usuários, objetivos, escopo e fora de escopo, critério de sucesso, estados
  de UX.
- **SPEC.md** — contratos de dados, eventos (se houver), estratégia de cache, o que é **reusado vs
  criado**, casos de borda.
  - **Mapa de reuso** (da etapa 3).
  - **Front + back?** Defina e confirme o contrato da API (rota + formato do DTO) ANTES de codar.
  - **Mudança no banco?** O delta exato: o que reusa, o que cria, qual índice mantém a query limitada.
    Migration só se o delta confirmado exigir, e ela remove as colunas mortas que substitui.
- **PLAN.md** — passos ordenados e testáveis, cada um verificável sozinho.

No fim, dê um **resumo de 30 segundos** das decisões (o que reusa, o que cria, trade-offs) para a
pessoa confirmar sem precisar ler os documentos.
