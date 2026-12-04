-- Classificação diária das notícias sem depender do aplicativo do Claude.
-- O agendador do banco chama a função de borda classificar-noticias, que lê as pendentes, pede a classificação
-- à API da Anthropic (modelo Haiku) e grava o resultado. A chave da API fica só nos segredos da função.
-- O esquema saude continua fechado: a função de borda só enxerga as duas funções abaixo, e só com um bilhete válido.

create extension if not exists pg_net;

-- Consumo real de cada rodada, informado pela API (as rodadas feitas à mão ficam sem esse dado).
alter table saude.news_classify_run add column input_tokens integer, add column output_tokens integer;

-- Bilhete de uso único: o agendador cria um e manda junto na chamada. Sem bilhete válido a função de borda
-- não lê nada nem chama a API, então ninguém de fora consegue gastar crédito chamando o endereço dela.
create table saude.news_job_token (
  token      uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now()
);
alter table saude.news_job_token enable row level security;
revoke all on saude.news_job_token from anon, authenticated;

-- Pendentes de classificação (título e 380 caracteres do trecho) e os rótulos de evento recentes, para reaproveitar.
create or replace function public.noticias_classificar_pendentes(p_token uuid, p_limite integer default 40)
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not exists (select 1 from saude.news_job_token t where t.token = p_token and t.created_at > now() - interval '10 minutes') then
    raise exception 'bilhete invalido ou vencido';
  end if;
  return jsonb_build_object(
    'itens', coalesce((select jsonb_agg(jsonb_build_object('id', x.id, 'fonte', x.name, 'titulo', x.title, 'trecho', x.trecho) order by x.id)
      from (select i.id, s.name, i.title, left(coalesce(i.excerpt, ''), 380) as trecho
              from saude.news_item i join saude.news_source s on s.id = i.source_id
             where i.relevant and not exists (select 1 from saude.news_classification c where c.item_id = i.id)
             order by i.id limit least(greatest(p_limite, 1), 60)) x), '[]'::jsonb),
    'eventos', coalesce((select jsonb_agg(distinct c.event) from saude.news_classification c
                          where c.event is not null and c.classified_at > now() - interval '14 days'), '[]'::jsonb));
end
$$;

-- Grava uma rodada. Só aceita item que ainda estava pendente; o bilhete é consumido aqui.
create or replace function public.noticias_classificar_gravar(p_token uuid, p_modelo text, p_tokens_entrada integer, p_tokens_saida integer, p_itens jsonb)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_run bigint;
  v_n integer;
begin
  delete from saude.news_job_token t where t.token = p_token and t.created_at > now() - interval '10 minutes';
  if not found then
    raise exception 'bilhete invalido ou vencido';
  end if;

  insert into saude.news_classify_run (model, items, input_chars, output_chars, input_tokens, output_tokens, note)
  values (p_modelo, 0, 0, 0, p_tokens_entrada, p_tokens_saida, 'automática: função de borda classificar-noticias')
  returning id into v_run;

  insert into saude.news_classification (item_id, run_id, is_health, themes, situation, geo_scope, summary, facilities, claims, event)
  select (e->>'id')::bigint, v_run, (e->>'saude')::boolean,
         case when (e->>'saude')::boolean then array(select jsonb_array_elements_text(e->'temas')) else '{}' end,
         e->>'situacao', e->>'abrangencia', e->>'resumo',
         array(select jsonb_array_elements_text(coalesce(e->'unidades', '[]'::jsonb))),
         coalesce(e->'alegacoes', '[]'::jsonb), nullif(e->>'evento', '')
    from jsonb_array_elements(p_itens) e
    join saude.news_item i on i.id = (e->>'id')::bigint and i.relevant
  on conflict (item_id) do nothing;
  get diagnostics v_n = row_count;

  insert into saude.news_item_municipality (item_id, ibge_code)
  select distinct c.item_id, m.cod
    from jsonb_array_elements(p_itens) e
    join saude.news_classification c on c.item_id = (e->>'id')::bigint and c.run_id = v_run and c.is_health
    cross join lateral jsonb_array_elements_text(coalesce(e->'municipios', '[]'::jsonb)) m(cod)
    join saude.municipality mu on mu.ibge_code = m.cod
  on conflict do nothing;

  update saude.news_classify_run r set
    items = v_n,
    input_chars = coalesce((select sum(length(i.title) + length(left(coalesce(i.excerpt, ''), 380)))
                              from saude.news_item i join saude.news_classification c on c.item_id = i.id where c.run_id = v_run), 0),
    output_chars = coalesce((select sum(length(coalesce(c.summary, '')) + length(c.claims::text) + length(array_to_string(c.facilities, ' ')) + length(coalesce(c.event, '')))
                               from saude.news_classification c where c.run_id = v_run), 0)
  where r.id = v_run;

  return jsonb_build_object('rodada', v_run, 'gravadas', v_n);
end
$$;

revoke all on function public.noticias_classificar_pendentes(uuid, integer) from public, anon, authenticated;
revoke all on function public.noticias_classificar_gravar(uuid, text, integer, integer, jsonb) from public, anon, authenticated;
grant execute on function public.noticias_classificar_pendentes(uuid, integer) to service_role;
grant execute on function public.noticias_classificar_gravar(uuid, text, integer, integer, jsonb) to service_role;

-- Disparo: se houver pendente, cria o bilhete e chama a função de borda (a resposta fica em net._http_response).
create or replace function saude.news_classify_trigger()
returns bigint
language plpgsql security definer set search_path = ''
as $$
declare
  v_token uuid;
begin
  delete from saude.news_job_token where created_at < now() - interval '1 hour';
  if not exists (select 1 from saude.news_item i where i.relevant
                   and not exists (select 1 from saude.news_classification c where c.item_id = i.id)) then
    return null;
  end if;
  insert into saude.news_job_token default values returning token into v_token;
  return net.http_post(
    url := 'https://kfjfctwnegtjlpnloinv.supabase.co/functions/v1/classificar-noticias',
    body := jsonb_build_object('token', v_token),
    headers := '{"Content-Type": "application/json"}'::jsonb,
    timeout_milliseconds := 145000);
end
$$;
revoke all on function saude.news_classify_trigger() from public, anon, authenticated;

-- Todo dia às 7h de Rio Branco (12h UTC), em até quatro lotes de 40 notícias com 10 minutos entre eles.
-- Lote sem pendente não chama a API.
select cron.schedule('classificacao-noticias', '0,10,20,30 12 * * *', $$select saude.news_classify_trigger()$$);

notify pgrst, 'reload schema';
