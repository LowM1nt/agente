-- Auditoria de 20/11/2026: o dono do painel passa a ser identificado pelo id do usuário (auth.uid()),
-- não pelo e-mail do token (o e-mail pode mudar; o id não). Todas as políticas usam esta função.
-- search_path vazio: ninguém consegue "sequestrar" a função criando objetos com o mesmo nome em outro schema.
create or replace function public.sou_o_dono() returns boolean
language sql stable
set search_path = ''
as $$
  select coalesce(auth.uid() = '{{PAINEL_UID}}'::uuid, false)
$$;
