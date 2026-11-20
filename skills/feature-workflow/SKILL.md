---
name: feature-workflow
description: Use ao construir uma feature nova ou mudar comportamento existente (tela, componente, endpoint, regra). Fluxo spec → plano → implementação enxuta → verificação final única → entrega. NÃO use para typo, texto, bump ou configuração pura.
---

# Feature workflow

**Princípio:** nenhum código antes de (1) entender o pedido, (2) procurar o que já existe e reusar,
e (3) escrever PRD + SPEC + PLAN. O objetivo é entregar **sem bug e sem retrabalho**, não rápido.
O planejamento precisa ser tão completo que a implementação **só implementa**: não decide, não
replaneja, não preenche lacuna.

Leia antes: `projeto.yaml` (caminhos, comandos, invariantes) e `regras-gerais.md` (sempre valem).

## Etapas — carregue SÓ o arquivo da etapa atual
Crie uma tarefa (todo) por etapa e siga em ordem. Não pule; não avance sem a evidência da etapa.
Se uma etapa mostrar que o plano está errado, volte para a etapa 4.

| # | Arquivo | O que sai |
| --- | --- | --- |
| 1 | `etapas/01-registro-e-branch.md` | tarefa registrada e branch criada |
| 2 | `etapas/02-entender.md` | área identificada e perguntas respondidas |
| 3 | `etapas/03-inventario.md` | mapa de reuso (o que existe e o modelo mais próximo) |
| 4 | `etapas/04-documentos.md` | PRD, SPEC e PLAN |
| 5 | `etapas/05-fechar-lacunas.md` | partes completas com cápsula e nível de modelo |
| 6 | `etapas/06-implementar.md` | uma parte por vez, só implementação, commit por parte |
| 7 | `etapas/07-verificacao-final.md` | testes e evidências, uma vez, no fim |
| 8 | `etapas/08-entrega.md` | roteiro de teste, aprovação e PR |

Mudança de 1 parte só: faça 6 → 7 → 8 direto, sem gerar plano em partes.

Skills relacionadas: `registro-de-trabalho`, `escopo-minimo`, `reuso-primeiro`,
`revisao-completa`, `revisao-de-pr`.
