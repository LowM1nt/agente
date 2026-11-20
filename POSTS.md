# POSTS.md — guia dos posts do LinkedIn

O redator segue este guia. A revisão semanal pode ajustá-lo com base no que funcionou.

## Regras

- Em português do Brasil, de 600 a 1.200 caracteres.
- Só quando houver entrega real. No máximo 3 por semana.
- Estrutura: gancho → problema → o que foi feito → o que eu aprendi → link para o repo.
- No máximo 3 hashtags, no fim.
- **Sempre claro quem fez:** "eu fiz" ou "meu agente fez". A autoria vem do `ACHIEVEMENTS.md`.
- Sem exagero, sem promessa, sem "revolucionário". Números só os que estão na PR.
- Sem emoji em excesso (no máximo 1) e sem lista de frases de efeito.
- Nada do trabalho: nenhum nome, cliente, dado, código ou sistema da empresa.
- Parágrafos curtos, com linha em branco entre eles.

## Formatos (alternar; nunca o mesmo duas vezes seguidas)

| Formato | Quando | Gancho típico |
| --- | --- | --- |
| Feature nova | Uma entrega visível, com print ou GIF | O problema que ela resolve |
| Lição aprendida | O agente errou e o processo mudou | O erro, dito de forma direta |
| Marco | Um número redondo ou a primeira vez de algo | O número |
| Resumo da semana | Sexta ou domingo, se houve 3 ou mais entregas | O que mudou de segunda para hoje |
| Decisão minha ("eu fiz") | Uma escolha de arquitetura, de processo ou do roadmap | A dúvida que eu tinha |

## Tom

| | "Eu fiz" | "Meu agente fez" |
| --- | --- | --- |
| Voz | Primeira pessoa: "decidi X porque Y; o resultado foi Z" | "Meu agente implementou X; o que me chamou a atenção foi Y" |
| Fontes | Meus commits, minhas decisões, o `DIARIO.md` | PRs e commits da identidade do agente |
| Ritmo | 1 a cada 2 ou 3 posts, se houver material | O padrão |

## Exemplo bom

> Meu agente de IA não abre uma PR sem provar o problema primeiro.
>
> Antes de escrever qualquer código, ele escreve o teste que precisa falhar. Se o teste passa de
> primeira, não há o que corrigir, e a tarefa para ali.
>
> Esta noite isso evitou uma PR inútil no calendário do portal: o "bug" era um dado de teste errado.
>
> O que eu aprendi montando isso: a regra mais barata de um agente é a que impede trabalho, não a
> que revisa trabalho.
>
> O código do agente e do portal é aberto: <link>
>
> #IA #DesenvolvimentoDeSoftware #OpenSource

## Exemplo ruim (não fazer)

> 🚀🔥 Mais um dia INCRÍVEL de muito código! Meu sistema revolucionário de IA está mudando o jogo!
> Fique ligado para novidades! 💜 #ia #tech #dev #code #programador #sucesso #foco

Por que é ruim: não diz o que foi feito, exagera, não tem link e tem hashtag demais.

## Checklist do revisor de post

- [ ] O que o post afirma está na PR ou no `ACHIEVEMENTS.md`.
- [ ] A autoria bate com o campo `autor`.
- [ ] Sem segredo, dado pessoal ou menção ao trabalho.
- [ ] Não se parece com nenhum dos últimos 10 posts.
- [ ] Tamanho, link e hashtags dentro das regras.
