-- Leitura pública das notícias classificadas, para o painel.
-- Devolve só o que já é público na origem (título, endereço, data, fonte) e o que este projeto produziu
-- (resumo, temas, situação, abrangência, municípios, números alegados). O trecho copiado do feed não sai daqui.
-- As tabelas do esquema saude continuam fechadas; a função é a única porta, e só de leitura.
create or replace function public.noticias_saude()
returns jsonb
language sql stable security definer set search_path = ''
as $$
  select jsonb_build_object(
    'consulta', (select to_char(max(ran_at) at time zone 'America/Rio_Branco', 'YYYY-MM-DD"T"HH24:MI')
                   from saude.news_collect_log where error is null and http_status = 200),
    'classificado_em', (select to_char(max(ran_at) at time zone 'America/Rio_Branco', 'YYYY-MM-DD"T"HH24:MI') from saude.news_classify_run),
    'pendentes', (select count(*) from saude.news_item i where i.relevant
                    and not exists (select 1 from saude.news_classification c where c.item_id = i.id)),
    'descartadas', (select count(*) from saude.news_classification where not is_health),
    'fontes', (select jsonb_agg(jsonb_build_object('id', id, 'nome', name, 'tipo', kind, 'site', site_url) order by name)
                 from saude.news_source where active),
    'itens', coalesce((select jsonb_agg(x.j order by x.d desc nulls last, x.id desc) from (
        select i.id, coalesce(i.published_at, i.collected_at) as d, jsonb_build_object(
          'id', i.id, 't', i.title, 'u', i.url, 'f', i.source_id,
          'd', to_char(coalesce(i.published_at, i.collected_at) at time zone 'America/Rio_Branco', 'YYYY-MM-DD'),
          'tm', c.themes, 's', c.situation, 'g', c.geo_scope, 'r', c.summary,
          'm', coalesce((select jsonb_agg(m.ibge_code order by m.ibge_code) from saude.news_item_municipality m where m.item_id = i.id), '[]'::jsonb),
          'un', c.facilities, 'al', c.claims, 'ev', c.event) as j
        from saude.news_item i join saude.news_classification c on c.item_id = i.id
        where c.is_health
          -- o ContilNet republica a mesma notícia em outro endereço: fica só a primeira
          and not exists (select 1 from saude.news_item j where j.source_id = i.source_id and j.title = i.title and j.id < i.id)
        order by coalesce(i.published_at, i.collected_at) desc nulls last
        limit 500) x), '[]'::jsonb));
$$;
revoke all on function public.noticias_saude() from public, authenticated;
grant execute on function public.noticias_saude() to anon;
