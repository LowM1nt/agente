-- Posts agendados e publicados, para o painel mostrar "próximo post" e permitir o veto.
-- O veto é um comando (cancelar_post com args.post_id), que o notebook executa.
create table if not exists public.posts (
  id            bigint primary key,          -- o mesmo id do Postgres local
  criado_em     timestamptz not null,
  texto         text not null,
  formato       text not null,
  autor         text not null,
  estado        text not null,
  publicar_em   timestamptz not null,
  publicado_em  timestamptz
);
alter table public.posts enable row level security;
drop policy if exists "dono le posts" on public.posts;
create policy "dono le posts" on public.posts for select using (public.sou_o_dono());
