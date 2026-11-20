-- Supabase do painel. Colar no SQL Editor do projeto.
-- Regra: só o MEU usuário lê e grava. O notebook usa a service_role (que ignora o RLS).
-- Troque o e-mail abaixo pelo e-mail da sua conta do painel.
-- Validado em Postgres 16 em 19/11/2026 (com o auth.jwt() simulado). No Supabase real, conferir na noite 4.

create or replace function public.sou_o_dono() returns boolean
language sql stable as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'SEU-EMAIL@exemplo.com'
$$;

-- Cópia dos eventos que o painel precisa (o notebook envia pela fila de saída).
create table if not exists public.eventos (
  id         bigint primary key,           -- o mesmo id do Postgres local
  ts         timestamptz not null,
  tipo       text not null,
  origem     text not null,
  tarefa_id  uuid,
  dados      jsonb not null default '{}'
);
create index if not exists eventos_por_tipo on public.eventos (tipo, ts desc);

-- Última sincronização ("última sincronização: há X min").
create table if not exists public.sincronizacao (
  id          int primary key default 1 check (id = 1),
  ultima_vez  timestamptz not null default now()
);
insert into public.sincronizacao (id) values (1) on conflict do nothing;

-- Comandos dados no painel. O notebook lê, confere a lista permitida e executa.
create table if not exists public.comandos (
  id           bigserial primary key,
  ts           timestamptz not null default now(),
  comando      text not null check (comando in (
                 'pausar', 'retomar', 'cancelar_post', 'trocar_perfil',
                 'cancelar_produto', 'despublicar_produto', 'marcar_publicado')),
  args         jsonb not null default '{}',
  estado       text not null default 'pendente' check (estado in ('pendente', 'executado', 'recusado')),
  executado_em timestamptz
);

alter table public.eventos        enable row level security;
alter table public.sincronizacao  enable row level security;
alter table public.comandos       enable row level security;

-- Pode rodar de novo: as políticas são recriadas.
drop policy if exists "dono le eventos" on public.eventos;
drop policy if exists "dono le sincronizacao" on public.sincronizacao;
drop policy if exists "dono le comandos" on public.comandos;
drop policy if exists "dono cria comandos" on public.comandos;

-- Só eu leio.
create policy "dono le eventos"        on public.eventos       for select using (public.sou_o_dono());
create policy "dono le sincronizacao"  on public.sincronizacao for select using (public.sou_o_dono());
create policy "dono le comandos"       on public.comandos      for select using (public.sou_o_dono());
-- Só eu crio comandos. Ninguém altera nem apaga pelo site.
create policy "dono cria comandos"     on public.comandos      for insert with check (public.sou_o_dono());

-- Lembretes:
-- 1. Authentication → desligar o cadastro público (só o meu usuário existe).
-- 2. O site usa a chave "anon". A "service_role" fica só no .env do notebook.
-- 3. Dados pessoais (CV, candidaturas) entram em tabelas próprias na fase 4, com a mesma regra.
