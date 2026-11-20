# Etapa 7 — Verificação final (uma vez, depois da última parte)

Leia o diff completo da feature e decida **quais superfícies ele toca**. Evidência é obrigatória
para toda superfície tocada e legitimamente "N/A" (citando o diff) para a que não foi tocada.
Rode cada superfície num subagente barato que devolve só o veredito + poucas linhas de evidência.

| Superfície | Quando | Evidência |
| --- | --- | --- |
| Testes + tipos | Sempre | Comandos `testar` e `tipos` do `projeto.yaml`; zero falha NOVA vs base |
| UI | Front mudou | Navegador: fluxo inteiro, todos os papéis de usuário se o comportamento depende de permissão; fidelidade medida, não a olho |
| Dados | Schema, query ou dado derivado mudou | Consulta no banco de dev: filtros de dono/tenant, campos derivados, plano da query |
| API | Endpoint criado ou alterado | `curl`: caminho feliz, bordas e um caso de **outro dono que deve ser recusado** |

Depois:
1. **Revisão adversarial por lente** (subagentes céticos em paralelo): correção · segurança (tenant,
   IDOR, concorrência) · duplicação · raio de impacto · invariantes do projeto. Achado confirmado →
   corrija agora, commit, verifique de novo.
2. **`revisao-completa`** no diff final.
3. **Pronto só se tudo for verdade:** testes e tipos verdes · evidência de cada superfície tocada ·
   toda mutação segura por tenant · schema verificado · raio de impacto checado.
