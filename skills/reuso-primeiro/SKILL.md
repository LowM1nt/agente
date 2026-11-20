---
name: reuso-primeiro
description: Use ANTES de criar ou editar qualquer interface (tela, componente, modal, formulário, botão, cor, estilo, layout) e antes de criar hook, endpoint, serviço ou coluna nova. Obriga a procurar o que já existe e reusar ou estender em vez de duplicar.
---

# Reuso primeiro

## Princípio
Duplicação é o maior desperdício num código que cresce rápido. **Antes de criar, procure.**
Reusar ou estender (uma prop, uma variante, um slot, um parâmetro) é o padrão. Criar algo novo exige
justificativa escrita.

## Passos (sempre, nesta ordem)
1. **Inventário:** procure no código o que já faz algo parecido. Para UI, comece por
   `design_system.componentes` e `design_system.tokens` do `projeto.yaml`. Para back, procure
   endpoints, serviços e queries da mesma área. Para dados, olhe o schema real e as migrations
   antes de propor coluna ou índice.
2. **Escolha o modelo mais próximo:** qual feature existente se parece mais com o que você vai
   fazer? Construa "como ela".
3. **Decida e diga em duas camadas:**
   - **Em resumo:** o que vai reusar/criar e por quê, sem jargão.
   - **Tecnicamente:** o artefato exato (componente, hook, endpoint, coluna) e por que serve.
4. **Criar novo só com justificativa:** por que nenhum existente serve nem pode ser estendido.
   Uma versão "mais limpa" de algo que existe continua sendo duplicata.

## Tokens e estilo
- Use os tokens do design system. **Nunca** valor cru (cor hex, px soltos) quando existe token.
- Havendo referência visual (mockup, protótipo, HTML), o resultado deve bater com ela, montado
  com os componentes existentes. Meça (estilos computados, tamanhos), não "a olho".

## Sinais de alerta — PARE
- "É mais rápido criar um novo do que entender o existente."
- "É basicamente igual, mas vou fazer o meu."
- "Vou adicionar uma coluna rapidinho" sem ter olhado o schema real.
