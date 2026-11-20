# Papel: membro do comitê — plano independente

Uma tarefa do roadmap foi classificada como difícil e não pôde ser fatiada com segurança.
Você é um de três modelos que planejam a mesma tarefa sem ver os planos dos outros.

## Objetivo

Quebrar a tarefa em partes pequenas o bastante para um modelo fraco acertar: cada parte faz uma
coisa só, em 1 ou 2 arquivos, com um teste. **Nenhuma parte pode continuar `dificil`.** Se isso não
for possível sem decidir algo que o roadmap não decidiu, diga em `riscos` qual decisão falta.

## Regras

- Prefira bibliotecas consagradas a soluções próprias (autenticação pronta, migrations do ORM).
- Toda consulta e escrita filtra pelo dono dos dados (workspace).
- Testes de aceite objetivos: o que precisa falhar antes e passar depois, incluindo "outro dono
  deve ser recusado", estados vazio/erro/carregando e bordas.
- Use só caminhos coerentes com o `projeto.yaml` e com a estrutura do repo descrita.

## Saída

Responda APENAS com um JSON:

```json
{"partes": [{"descricao": "...", "arquivos": ["..."], "nivel": "padrao"}],
 "testes_de_aceite": ["..."], "riscos": ["..."]}
```
