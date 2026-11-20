# agente

Agente autônomo de portfólio: de madrugada, num notebook (WSL2), ele lê o roadmap dos meus
projetos, escreve os testes de aceite, implementa, passa pelos portões, é revisado por outro
modelo e abre uma PR em rascunho. Tudo o que ele faz fica registrado como dele.

## Como funciona

```
timers do systemd ─► agente-noite ─► agente-rodar <papel> ─► harness do perfil ativo ─► modelo
                         │
                         ├─ planejar → testes de aceite → implementar → portões → revisar → PR
                         ├─ checkpoint por etapa (Postgres: tabela tarefas)
                         └─ fila de saída: push, PR e Discord só quando há internet
```

| Peça | O que faz |
| --- | --- |
| `bin/agente` | CLI: `modo`, `testar`, `status`, `pausar`, `retomar`, `noite`, `uso` |
| `bin/agente-rodar` | Único caminho para chamar um modelo: cadeia de fallback, schema, uso de tokens |
| `bin/agente-noite` | O ciclo noturno, com checkpoint e retomada |
| `bin/agente-semanal` | Teste do perfil grátis e resumo da semana (domingo) |
| `bin/vigia-conexao` | Detecta queda de internet; o agente dorme em vez de falhar |
| `bin/fila-saida` | Envia push, PR e avisos em ordem, com backoff |
| `bin/portoes` | Tipos, lint, testes, build, Semgrep e busca de segredos |
| `modelos.yaml` | O switch de perfis: `assinatura`, `gratis`, `barato`, `qualidade` |
| `prompts/`, `schemas/` | Um prompt por papel; toda saída de modelo é validada por JSON Schema |
| `units/` | Services e timers do systemd |

## Regras que o código garante

- Nenhum script cita um modelo: tudo passa pelo `modelos.yaml`.
- O revisor nunca é o mesmo modelo do executor (`agente-rodar --excluir-modelo`).
- O modelo não faz push, merge, PR nem `curl`: permissões fechadas no harness; os scripts fazem.
- Duas falhas na mesma tarefa e ela vira lição (`LESSONS.md`), não PR.
- Queda de internet não é falha: o agente espera e retoma da mesma etapa.
- Kill switch: `agente pausar` (ou o arquivo `PAUSADO`).

## Uso

```bash
agente status              # o que está acontecendo
agente modo gratis         # troca de perfil
agente testar gratis       # chamada mínima em cada papel do perfil
agente noite               # roda o ciclo agora, fora da janela
agente uso 7               # requisições e tokens da semana
```

## Testes

```bash
bats tests/
```

Os testes usam um banco `agente_teste` e harnesses falsos em `tests/falsos/`: não gastam cota.
