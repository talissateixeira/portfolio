-- ============================================================================
-- banco-atualizacao-central.sql (Talissa Müller)
-- ============================================================================
-- A Central de Conteúdo (o painel do sistema, que mora no Mac) dentro do
-- painel adm, protegida pelo login.
--
-- COMO USAR: Supabase (entrar com "Continue with GitHub") > projeto
-- "talissateixeira's Project" > SQL Editor > New query > cole isto > Run.
-- Só precisa rodar uma vez. Não mexe em nada que já existe.
--
-- Como funciona:
-- - A tabela central_pagina guarda UMA linha: a Central pronta, já com os
--   números dentro. Só quem está logada no adm consegue ler (RLS).
-- - Quem grava é o Mac da Tali (script meu-sistema/dashboard/enviar-para-adm.py,
--   rodado pelo radar diário), pela função central_salvar. A função só aceita
--   quem tiver a chave guardada no Mac; aqui fica só a impressão digital dela
--   (sha256), que não serve pra descobrir a chave.
-- ============================================================================

create table if not exists central_pagina (
  id int primary key default 1 check (id = 1),
  html text not null,
  atualizado_em timestamptz not null default now()
);

alter table central_pagina enable row level security;

drop policy if exists "Você pode ler a sua Central" on central_pagina;
create policy "Você pode ler a sua Central"
  on central_pagina for select
  to authenticated
  using (true);

create or replace function central_salvar(p_chave text, p_html text)
returns timestamptz
language plpgsql
security definer
set search_path = public
as $$
declare
  quando timestamptz := now();
begin
  if encode(sha256(convert_to(p_chave, 'UTF8')), 'hex') <> '86e7beb41ef46a73923b7813570839dd82b9264358e5fc313b294c86ab816b60' then
    raise exception 'chave inválida';
  end if;
  insert into central_pagina (id, html, atualizado_em)
  values (1, p_html, quando)
  on conflict (id) do update set html = excluded.html, atualizado_em = excluded.atualizado_em;
  return quando;
end;
$$;

revoke all on function central_salvar(text, text) from public;
grant execute on function central_salvar(text, text) to anon, authenticated;
