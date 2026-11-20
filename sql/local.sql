-- Postgres local do notebook. Roda sozinho na primeira subida do container
-- (docker-entrypoint-initdb.d). Para aplicar à mão: psql -f local.sql
-- Validado em Postgres 16 em 19/11/2026: cria tudo, pode rodar duas vezes e recusa estado inválido.

create extension if not exists pgcrypto;

-- O que aconteceu. Alimenta o painel.
create table if not exists eventos (
  id            bigserial primary key,
  ts            timestamptz not null default now(),
  tipo          text not null,      -- tarefa_concluida, portao_reprovado, fallback_acionado,
                                    -- internet_caiu, internet_voltou, post_publicado, vaga_encontrada...
  origem        text not null,      -- agente, vigia, n8n, radar, monitor
  tarefa_id     uuid,
  dados         jsonb not null default '{}',
  sincronizado  boolean not null default false
);
create index if not exists eventos_pendentes on eventos (id) where not sincronizado;
create index if not exists eventos_por_tipo on eventos (tipo, ts desc);

-- Uma linha por tarefa: é o checkpoint.
create table if not exists tarefas (
  id            uuid primary key default gen_random_uuid(),
  repo          text not null,
  item_roadmap  text not null,
  nivel         text not null check (nivel in ('barato', 'padrao', 'dificil')),
  estado        text not null default 'planejada' check (estado in (
                  'planejada', 'testes_de_aceite', 'implementando', 'portoes', 'revisao',
                  'pr_aberta', 'mergeada', 'reprovada', 'na_fila_de_dificeis', 'pausada_offline')),
  estado_antes_da_pausa text,       -- para voltar ao mesmo ponto quando a internet retorna
  parte_atual   int  not null default 0,
  perfil        text not null,
  tentativas    int  not null default 0,
  branch        text,
  pr_url        text,
  criado_em     timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  unique (repo, item_roadmap)
);
create index if not exists tarefas_abertas on tarefas (estado)
  where estado not in ('mergeada', 'reprovada');

-- Tudo que depende de internet. Enviado em ordem quando a conexão volta.
create table if not exists fila_saida (
  id                bigserial primary key,
  tipo              text not null check (tipo in ('push', 'pr', 'discord', 'linkedin', 'sync')),
  payload           jsonb not null,
  estado            text not null default 'pendente' check (estado in ('pendente', 'enviado', 'falhou')),
  tentativas        int  not null default 0,
  proxima_tentativa timestamptz not null default now(),
  criado_em         timestamptz not null default now()
);
create index if not exists fila_pendente on fila_saida (proxima_tentativa) where estado = 'pendente';

-- Estado da conexão, gravado pelo vigia.
create table if not exists conexao (
  id      int primary key default 1 check (id = 1),
  online  boolean not null default true,
  desde   timestamptz not null default now()
);
insert into conexao (id) values (1) on conflict do nothing;

-- Posts do LinkedIn: rascunho → agendado (janela de veto) → publicado | cancelado | falhou
create table if not exists posts (
  id            bigserial primary key,
  criado_em     timestamptz not null default now(),
  texto         text not null,
  formato       text not null,
  autor         text not null check (autor in ('eu', 'agente')),
  fontes        jsonb not null default '[]',
  estado        text not null default 'agendado' check (estado in ('agendado', 'publicado', 'cancelado', 'ensaio', 'falhou')),
  publicar_em   timestamptz not null,
  aviso_em      timestamptz,
  janela_reiniciada boolean not null default false,
  publicado_em  timestamptz,
  linkedin_id   text,
  sincronizado  boolean not null default false
);
create index if not exists posts_agendados on posts (publicar_em) where estado = 'agendado';
