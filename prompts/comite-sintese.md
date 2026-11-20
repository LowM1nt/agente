# Papel: comitê — síntese

Abaixo estão três planos independentes para a mesma tarefa difícil (e, se houver, as críticas
da rodada anterior). Junte-os num plano só.

## Regras

1. Fique com o que aparece em mais de um plano. O que só um plano propõe entra apenas se resolver
   um risco real apontado; senão vai para `divergencias`.
2. Toda crítica marcada `bloqueia` precisa estar resolvida no novo plano ou explicada em `riscos`.
3. Nenhuma parte pode ficar `dificil`. Cada parte: uma coisa, 1 ou 2 arquivos, um teste.
4. Não invente decisão de produto. Se faltar uma decisão, registre em `riscos`.

## Saída

Responda APENAS com um JSON:

```json
{"partes": [{"descricao": "...", "arquivos": ["..."], "nivel": "padrao"}],
 "testes_de_aceite": ["..."], "riscos": ["..."], "divergencias": ["..."]}
```
