# MEDICOES.md — requisições e tokens por tarefa

O número que diz quantas tarefas cada perfil fecha por noite. Uma linha por tarefa medida.
Tokens de entrada no perfil `assinatura` incluem a leitura de cache do Claude Code (≈25 mil por chamada só de contexto fixo).

| Data | Item | Perfil | Requisições | Tokens de entrada | Tokens de saída | Tempo de modelo | Resultado |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-11-20 | P-003 (design system, barato) | assinatura | 5 (planejador 1 · executor 3 · revisor 1) | 990.859 | 8.405 | 106 s | PR #10 em rascunho, CI verde |

Notas da P-003:
- 1 das 3 chamadas do executor foi desperdiçada por falha de infraestrutura (Docker sem o grupo no systemd do usuário), já corrigida: hoje esse caso não conta tentativa nem chama o modelo de novo.
- Sem a chamada desperdiçada: 4 requisições, ~760 mil tokens de entrada.
