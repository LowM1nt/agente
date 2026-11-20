# Etapa 5 — Fechar todas as lacunas

A implementação parte de **zero ambiguidade**. Toda parte do PLAN precisa ser implementável num
contexto novo, sem decidir nada.

1. **Tudo que o usuário vê é decidido aqui:** vazio, erro, carregando, ordenação, variações de
   permissão. "Se o resultado é observável, nunca é detalhe."
2. **Cápsula por parte** (4 a 10 linhas, embaixo da linha da parte no ledger):
   arquivos exatos, alvos de reuso/criação (do mapa), fatia do contrato, testes que a verificação
   final deve cobrir, critério de aceite.
3. **Nível de modelo e superfícies por parte**, na própria linha:
   `- [ ] P1 — <título> · nivel: padrao · repo: web · superficies: ui, api`
4. **Crítico de completude:** um subagente cético procura lacunas em cada parte ("um executor num
   contexto novo encontraria uma decisão que ninguém tomou?"). Feche todas e rode de novo até voltar
   limpo.
5. Crie o ledger `IMPLEMENTATION.md` com uma linha por parte + `- [ ] VF — Verificação final`.
