-- O painel mostra qual perfil de modelos está ativo e permite trocar (comando trocar_perfil).
alter table public.sincronizacao add column if not exists perfil_ativo text;
alter table public.sincronizacao add column if not exists perfis_disponiveis text[];
