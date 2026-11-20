---
name: escopo-minimo
description: Use antes de propor qualquer correção ou mudança, e sempre que o escopo começar a crescer ("já que estou aqui", "aproveito e..."). Garante a menor mudança segura e testável para o problema real; o resto vira backlog.
---

# Escopo mínimo — apaixonar-se pelo problema, não pela solução

## Princípio
Entender e resolver **o problema**, com a **menor mudança** que o resolve e que se prova com um
teste simples (falha antes, passa depois). Solução rápida e confiável primeiro; a versão "perfumada"
vai para o backlog.

## Passos
1. **Diga o problema em uma frase** e **como ele foi evidenciado** (log, teste, reprodução, print).
   Sem evidência, ainda não é um problema confirmado: investigue antes.
2. **Proponha a menor mudança** que resolve exatamente esse problema.
3. **Defina o teste** que falha hoje e vai passar depois. Se não dá para testar, a mudança está
   grande ou mal definida: reduza.
4. **Separe o que é extra:** log a mais, casos vizinhos, limpeza, generalização, refactor.
   Cada extra vira um item de backlog (skill `registro-de-trabalho`, com o rótulo de backlog do
   `projeto.yaml`): título curto e até ~8 linhas dizendo o que acontece, o que seria feito, onde,
   e por que ficou para depois.
5. **Seja o regulador:** se você (ou quem pediu) ampliar o escopo no meio do caminho, pare e
   lembre deste princípio. Ampliar é uma decisão consciente, nunca um deslize.

## Sinais de alerta — PARE
- "Já que estou mexendo aqui, vou arrumar também..." → backlog.
- "Vou generalizar para servir em outros casos" → só se o problema atual exigir.
- "Não dá para testar isso fácil" → a mudança está grande demais.
- Diff crescendo além do que a frase do problema justifica.
