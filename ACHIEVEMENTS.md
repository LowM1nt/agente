# ACHIEVEMENTS.md — entregas

A fonte única do portfólio, do currículo e dos posts. O agente acrescenta uma linha por entrega
mergeada; eu acrescento as minhas. **A autoria vem daqui:** um post "eu fiz" só pode citar linhas
com `autor: eu`.

Formato:

`AAAA-MM-DD · projeto · entrega · stack · métrica · autor: eu | agente · link`

- **entrega:** o que passou a existir, do ponto de vista de quem usa
- **métrica:** um número verificável (testes, tempo, tamanho), ou `-`
- **link:** a PR ou o commit

---

<!-- exemplos (apagar quando houver entregas reais):
2026-11-20 · portal · calendário mostra os deploys da semana · React, .NET 8 · 14 testes · autor: agente · https://github.com/<usuario>/portal/pull/12
2026-11-20 · agente · defini os portões e o comitê para partes difíceis · Bash, systemd · - · autor: eu · https://github.com/<usuario>/agente/commit/abc123
-->
2026-11-20 · portal · web e painel usam o design system Madrugada, tema escuro padrão e claro por data-theme · React, CSS · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/10
2026-11-20 · portal · painel mostra a visão geral da noite (números, tarefas, próximo post, precisa de você) e o botão Pausar agente · React, Supabase · CI 7/7, revisado 2x · autor: agente · https://github.com/LowM1nt/portal/pull/12
2026-11-20 · portal · painel ganhou a aba Performance (PRs por noite, aprovação nos portões, tokens por tarefa, fila de difíceis, fallbacks) · React, Supabase · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/14
2026-11-20 · portal · API valida o login do Supabase, cria o workspace pessoal e isola os dados por workspace (404 para outro dono) · .NET 8, EF Core, Testcontainers · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/18
2026-11-20 · portal · web entra com Supabase Auth e escolhe o workspace ativo, enviando-o em toda chamada à API · React, Supabase · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/19
2026-11-20 · portal · modelo de dados de repositórios, deploys e PRs com isolamento por workspace e migrations testadas do zero · .NET 8, EF Core, Testcontainers · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/20
2026-11-20 · portal · API de deploys: criar, listar por semana, editar e cancelar, isolada por workspace · .NET 8, EF Core · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/21
2026-11-20 · portal · tela do calendário mostra os deploys da semana, navega entre semanas e vira lista no celular · React · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/22
2026-11-20 · portal · visão geral do painel lê os dados reais pelo contrato (com teste de contrato) e segue o layout da prévia do design system · React, Supabase · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/32
2026-11-20 · portal · login centralizado num cartão no painel e no web · React · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/34
2026-11-20 · portal · painel mostra o perfil de modelos ativo e troca de perfil com confirmação · React, Supabase · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/35
2026-11-20 · portal · acabamento do painel fiel à prévia (PRs com merge, gasto em R$, tarefas com título) · React · CI 7/7 · autor: agente (teste completado por mim) · https://github.com/LowM1nt/portal/pull/36
2026-11-20 · portal · acabamento da performance e da visão geral (títulos das tarefas, abas e números no padrão do design system) · React · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/38
2026-11-20 · portal · workspace de demonstração só leitura com dados fictícios, aberto sem login · .NET 8, React · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/40
2026-11-20 · portal · configuração do token do GitHub por workspace, criptografado e com chaves persistidas · .NET 8 · CI 7/7 · autor: agente (correção de persistência por mim) · https://github.com/LowM1nt/portal/pull/43
2026-11-20 · portal · importação das PRs abertas do GitHub por workspace (ETag, limite da API, sem duplicar) · .NET 8 · CI 7/7 · autor: agente (campos e deduplicação completados por mim) · https://github.com/LowM1nt/portal/pull/44
2026-11-20 · portal · status de CI de cada PR importada do GitHub (sucesso, falhou, rodando, sem CI) · .NET 8 · CI 7/7 · autor: agente (consistência do SHA completada por mim) · https://github.com/LowM1nt/portal/pull/45
2026-11-20 · portal · sincronização automática com o GitHub a cada 10 minutos, isolando falhas por workspace · .NET 8 · CI 7/7 · autor: agente · https://github.com/LowM1nt/portal/pull/46
2026-11-20 · portal · API da fila de revisão de PRs (aguardando revisão, filtros por repositório e revisor) · .NET 8 · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/48
2026-11-20 · portal · tela da fila de revisão de PRs com filtros e status de CI · React · CI 7/7, aprovada de primeira · autor: agente · https://github.com/LowM1nt/portal/pull/49
