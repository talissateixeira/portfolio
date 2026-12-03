-- ============================================================================
-- banco-atualizacao-central-dados.sql (Talissa Müller)
-- ============================================================================
-- A aba Central passa a ser desenhada pelo próprio adm (no visual das outras
-- abas). Por isso o Mac agora manda só os DADOS (números, fila, pautas e
-- quadro), e não mais a página pronta.
--
-- COMO USAR: Supabase > projeto "talissateixeira's Project" > SQL Editor >
-- New query > cole isto > Run. Só precisa rodar uma vez.
-- Precisa do banco-atualizacao-central.sql rodado antes (já foi, 2026-12-03).
-- ============================================================================

alter table central_pagina add column if not exists dados jsonb;
alter table central_pagina alter column html drop not null;

create or replace function central_salvar_dados(p_chave text, p_dados jsonb)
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
  insert into central_pagina (id, dados, html, atualizado_em)
  values (1, p_dados, null, quando)
  on conflict (id) do update set dados = excluded.dados, html = null, atualizado_em = excluded.atualizado_em;
  return quando;
end;
$$;

revoke all on function central_salvar_dados(text, jsonb) from public;
grant execute on function central_salvar_dados(text, jsonb) to anon, authenticated;

-- A função antiga (que mandava a página pronta) não é mais usada.
drop function if exists central_salvar(text, text);
