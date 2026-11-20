# Etapa 1 — Registro e branch

1. **Registre o trabalho** com a skill `registro-de-trabalho` (investigação curta, tarefa curta,
   link em uma linha). Já existe tarefa? Reuse.
2. **Branch:** confirme a base (`branch_base` do `projeto.yaml`, ou a que a pessoa disser) e o slug.
   Mostre os comandos e, após UMA confirmação, rode em todos os repos que a feature pode tocar:
   ```
   git checkout <base> && git pull
   git checkout -b feature/<slug>    # já existe? git checkout feature/<slug>
   ```
   Crie a branch em todos os repos envolvidos, mesmo os que ainda não serão tocados. Nunca trabalhe
   direto na base.
