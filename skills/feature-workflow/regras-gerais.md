# Regras gerais (valem em todas as etapas)

## Sem preguiça — o caminho fundamentado, não o rápido
Sob pressa, cansaço ou "deve estar ok", você AINDA: procura antes de criar, prova com evidência
antes de dizer "pronto" e segue a referência visual exatamente. Velocidade vem de implementar enxuto
e verificar tudo uma vez no fim — nunca de pular um portão.

| Racionalização | Realidade |
| --- | --- |
| "Isso ainda não existe, vou criar" | Você não sabe até procurar. Procure no front E no back. |
| "Simples demais para testar" | Código simples quebra. Toda parte é coberta na verificação final. |
| "Parece certo" | Sem evidência (teste, navegador, dado, API) não está pronto. |
| "Vou só adicionar uma coluna" | Olhe o schema real primeiro. Coluna "mais limpa" ainda é duplicata. |

Frases que significam PARE: "só dessa vez", "é basicamente igual", "já sei o que faz",
"eu fundamento depois que funcionar".

## Como explicar decisões — duas camadas
- **Em resumo:** linguagem simples, o quê e por quê.
- **Tecnicamente:** o artefato exato (componente, hook, endpoint, método) e por que serve.
Para decisões técnicas, dê 2 ou 3 opções com prós e contras **e a sua recomendação**. Nunca uma
pergunta aberta que a pessoa talvez não saiba responder.

## Níveis de modelo — o mais barato que resolve
Os níveis vêm do `modelos.yaml` (`barato`, `padrao`, `dificil`); o perfil ativo diz qual modelo
atende cada um.
| Nível | Quando |
| --- | --- |
| barato | mecânico, sem julgamento: renomear, texto, token de cor, CRUD com contrato pronto |
| padrao | trabalho normal com padrão conhecido (default) |
| dificil | concorrência, tempo real, migration que consolida schema, contrato entre repos, performance sutil |
Planejamento e verificação final rodam no nível mais alto disponível: uma lacuna no plano é o bug
mais caro.

## Delegar a coleta, manter a decisão
Leitura pesada (docs, inventário, grep, schema) vai para subagentes baratos que devolvem um resumo.
A decisão de reusar ou criar fica com você.

## O que nunca se dispensa
Testes e tipos verdes, isolamento por tenant/usuário em toda mutação, schema verificado, evidência
para toda superfície tocada. "Pode subir mesmo assim" dispensa só o teste manual da pessoa — e só
com uma confirmação explícita, registrada.
