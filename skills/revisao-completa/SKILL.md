---
name: revisao-completa
description: Use depois de implementar uma feature ou correção e antes de abrir a PR. Revisão do próprio trabalho em 7 critérios, com severidade; achados críticos e maiores bloqueiam a PR.
---

# Revisão completa (7 critérios)

Revise o **diff inteiro** da mudança. Para cada critério, responda a pergunta e registre os achados
com severidade. Se o harness permitir, rode cada critério num subagente "cético" (instruído a
**refutar**: na dúvida, é problema) e junte os resultados.

## Os 7 critérios
1. **Pontos cegos** — o que estou deixando passar? Bordas (vazio, máximo, nulo), falhas de serviço
   externo e de rede, concorrência (dois usuários ao mesmo tempo), ordem de chamada errada.
2. **Clareza e consistência** — outra pessoa entende? Nomes dizem o que fazem, estrutura lógica,
   segue os padrões já existentes, nada surpreendente.
3. **Manutenção** — dá para mudar com segurança? Acoplamento, coesão, duplicação, testes cobrindo.
4. **Segurança** — dá para explorar? Validação de entrada, autenticação, autorização, isolamento por
   tenant/usuário (um id de outro dono funciona?), injeção (SQL, XSS, comando), dados sensíveis em log.
5. **Performance** — escala? Complexidade, N+1, índice, consulta sem limite, re-render, requisição
   desnecessária, payload grande, cache.
6. **Documentação** — o "porquê" das decisões não óbvias está escrito? API pública documentada?
7. **Padrões e estilo** — convenções do projeto, tipagem completa, lint e formatação passando.

## Severidade
| Severidade | Exemplos | Ação |
| --- | --- | --- |
| Crítica | segurança, perda de dados, crash | Corrigir antes da PR |
| Maior | bug relevante, problema de performance | Corrigir antes da PR |
| Menor | clareza, estilo, melhoria pequena | Corrigir se barato; senão, backlog |

## Saída
- Lista por critério: ✅ ok ou achados com severidade, `arquivo:linha` e correção proposta.
- Corrija os críticos e maiores, **rode os testes de novo** e só então abra a PR.
- Melhorias fora do escopo do problema → backlog (`escopo-minimo`).
