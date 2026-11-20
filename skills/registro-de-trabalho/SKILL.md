---
name: registro-de-trabalho
description: Use antes de começar qualquer correção de bug ou feature nova, e para registrar itens de backlog. Cria uma tarefa curta, em linguagem natural, na ferramenta definida no projeto.yaml. É registro, não bloqueio.
---

# Registro de trabalho

## Princípio
Todo trabalho de desenvolvimento deixa um rastro curto **antes** de começar: o que está acontecendo
(ou o que será feito), onde, e como será resolvido. A tarefa é **registro, não portão**: crie, avise
o link em uma linha e siga trabalhando.

## Quando usar
- Antes de corrigir um bug ou começar uma feature.
- Para cada item de backlog que saiu de uma correção (ver `escopo-minimo`).

## Quando NÃO usar
- Trabalho trivial: typo, texto, configuração, bump de versão.
- Investigação sem intenção de corrigir agora.
- Já existe tarefa para o mesmo trabalho: **reuse, não duplique**.
- A pessoa disse "sem tarefa dessa vez".

## Passos
1. **Investigação curta:** o suficiente para nomear o sintoma ou objetivo e onde ele mora.
2. **Procure tarefa existente** com o mesmo assunto. Achou → use essa.
3. **Crie a tarefa** em `registro_de_tarefas` do `projeto.yaml`:
   - `github-issues` → `gh issue create --repo <destino> --title ... --body ...`
   - `arquivo` → acrescente uma entrada datada no arquivo de destino.
   - outras ferramentas → pela integração disponível (CLI, API ou MCP).
4. **Formato:**
   - **Título:** curto, diz o problema ou o objetivo.
   - **Descrição:** até ~8 linhas em linguagem natural: o que acontece / o que será feito, onde,
     e como você vai resolver. Backlog: diga também por que ficou para depois.
   - **Nada de** SQL, stack trace ou critério de aceite: isso vive na spec e na PR.
5. **Avise em uma linha** (link ou id) e siga.
