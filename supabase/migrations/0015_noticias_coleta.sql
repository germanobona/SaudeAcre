-- Notícias sobre a saúde do Acre: lista fechada de fontes e coleta automática pelos feeds (RSS), feita pelo próprio banco.
-- A coleta não usa modelo de linguagem: lê o feed, grava título, link, data e o trecho que o feed divulga,
-- e marca como relevante o que passa num filtro de palavras. Classificação e resumo ficam para outra etapa.
-- Cada leitura de cada fonte fica registrada em news_collect_log, inclusive as que falharam.

create table saude.news_source (
  id         text primary key,
  name       text not null,
  kind       text not null check (kind in ('oficial', 'controle', 'imprensa', 'nacional')),
  -- saude_acre: tudo o que o feed traz interessa; acre: precisa de termo de saúde; saude: precisa citar o Acre
  scope      text not null check (scope in ('saude_acre', 'acre', 'saude')),
  feed_url   text not null unique,
  site_url   text not null,
  active     boolean not null default true,
  checked_on date not null,  -- data em que o feed foi conferido à mão
  note       text
);

create table saude.news_item (
  id            bigint generated always as identity primary key,
  source_id     text not null references saude.news_source,
  url           text not null unique,
  guid          text,
  title         text not null,
  excerpt       text,          -- trecho divulgado pelo próprio feed, sem HTML, até 600 caracteres
  categories    text[] not null default '{}',
  published_at  timestamptz,   -- data informada pela fonte; null quando o feed não traz ou não deu para ler
  collected_at  timestamptz not null default now(),
  relevant      boolean not null,
  matched_terms text[] not null default '{}'
);
create index news_item_relevant_idx on saude.news_item (relevant, published_at desc);

create table saude.news_collect_log (
  id          bigint generated always as identity primary key,
  ran_at      timestamptz not null default now(),
  source_id   text not null references saude.news_source,
  http_status integer,
  items_read  integer,
  items_new   integer,
  items_relevant integer,
  error       text
);
create index news_collect_log_ran_idx on saude.news_collect_log (ran_at);

alter table saude.news_source enable row level security;
alter table saude.news_item enable row level security;
alter table saude.news_collect_log enable row level security;
revoke all on saude.news_source, saude.news_item, saude.news_collect_log from anon, authenticated;

-- Tira HTML e converte entidades (&#8211;, &nbsp;, &amp; ...) em texto corrido.
create or replace function saude.news_clean(t text) returns text
language plpgsql immutable set search_path = '' as $fn$
declare m text[];
begin
  if t is null then return null; end if;
  t := regexp_replace(t, '<[^>]+>', ' ', 'g');
  for m in select distinct regexp_matches(t, '&#(\d{1,7});', 'g') loop
    t := replace(t, '&#' || m[1] || ';', case when m[1]::int between 32 and 1114111 then chr(m[1]::int) else ' ' end);
  end loop;
  t := replace(replace(replace(replace(replace(replace(replace(t,
       '&nbsp;', ' '), '&quot;', '"'), '&apos;', ''''), '&hellip;', '…'), '&lt;', '<'), '&gt;', '>'), '&amp;', '&');
  return nullif(btrim(regexp_replace(t, '\s+', ' ', 'g')), '');
end;
$fn$;

create or replace function saude.news_date(t text) returns timestamptz
language plpgsql stable set search_path = '' as $fn$
begin
  return btrim(t)::timestamptz;
exception when others then
  return null;
end;
$fn$;

create or replace function saude.collect_news() returns text
language plpgsql set search_path = '' as $fn$
declare
  -- prefixos procurados no início de palavra, em texto minúsculo e sem acento
  c_saude constant text[] := array[
    'saude', 'hospital', 'maternidade', 'pronto-socorro', 'pronto socorro', 'upa\M', 'ubs\M', 'uti\M', 'samu\M', 'sus\M', 'caps\M', 'tfd\M',
    'sesacre', 'semsa', 'fundhacre', 'huerb', 'hemoacre', 'dsei', 'anvisa', 'vigilancia sanitaria', 'vigilancia epidemiologica',
    'medic[oa]s?\M', 'medicament', 'medicina', 'enfermei', 'paciente', 'leitos? de\M', 'tratamento', 'diagnostic', 'cirurgi', 'transplante', 'hemodialise', 'ambulancia', 'farmacia', 'tratamento fora',
    'doenca', 'surto', 'epidem', 'endemi', 'virus', 'vacina', 'imuniza', 'dengue', 'malaria', 'zika', 'chikungunya', 'oropouche',
    'leishmaniose', 'hepatite', 'sarampo', 'coqueluche', 'tuberculose', 'hanseniase', 'covid', 'gripe', 'influenza', 'hiv\M', 'aids\M', 'sifilis',
    'cancer', 'oncolog', 'diabetes', 'hipertens', 'psiquiatr', 'gestante', 'pre-natal', 'partos?\M', 'desnutri', 'intoxica', 'mortalidade',
    'qualidade do ar'];
  c_acre constant text[] := array['acre\M', 'acrean', 'rio branco', 'cruzeiro do sul'];
  s record; v_status integer; h text; doc xml;
  v_read integer; v_new integer; v_rel integer; v_tot_new integer := 0; v_tot_rel integer := 0; v_falhas integer := 0;
begin
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');  -- 14 fontes x 8 s cabe no limite de 2 min do banco
  for s in select * from saude.news_source where active order by id loop
    v_status := null; v_read := null; v_new := null; v_rel := null;
    begin
      select r.status, r.content into v_status, h
        from extensions.http(('GET', s.feed_url, array[extensions.http_header('User-Agent', 'Mozilla/5.0 (compatible; data-research)')], null, null)::extensions.http_request) r;
      if v_status is distinct from 200 or h is null then raise exception 'resposta diferente de 200'; end if;
      doc := xmlparse(document regexp_replace(h, '^[^<]+', ''));

      select count(*) into v_read from xmltable('//item' passing doc columns link text path 'link');

      with f as (
        select btrim(x.link) as url, nullif(btrim(x.guid), '') as guid, saude.news_clean(x.title) as title,
               left(regexp_replace(saude.news_clean(x.description), '\s*(The post|O post) .* (appeared first on|apareceu primeiro em) .*$', ''), 600) as excerpt, saude.news_date(x.pubdate) as published_at,
               coalesce((select array_agg(saude.news_clean(c::text)) from unnest(xpath('//text()', xmlelement(name r, x.cats))) c
                          where saude.news_clean(c::text) is not null), '{}') as categories
        from xmltable('//item' passing doc columns
               title text path 'title', link text path 'link', guid text path 'guid',
               pubdate text path 'pubDate', description text path 'description', cats xml path 'category') x
      ), g as (
        select f.*, (select coalesce(array_agg(regexp_replace(p, '\\M|s\?|\[oa\]', '', 'g')), '{}')
                       from unnest(case s.scope when 'saude' then c_acre else c_saude end) p
                      where translate(lower(f.title || ' ' || coalesce(f.excerpt, '') || ' ' || array_to_string(f.categories, ' ')),
                                      'áàâãäéèêëíìîïóòôõöúùûüç', 'aaaaaeeeeiiiiooooouuuuc') ~ ('\m' || p)) as matched
        from f where f.url ~ '^https?://' and f.title is not null
      ), ins as (
        insert into saude.news_item (source_id, url, guid, title, excerpt, categories, published_at, relevant, matched_terms)
        select s.id, g.url, g.guid, g.title, g.excerpt, g.categories, g.published_at,
               s.scope = 'saude_acre' or cardinality(g.matched) > 0, g.matched
        from g
        on conflict (url) do nothing
        returning relevant
      )
      select count(*), count(*) filter (where relevant) into v_new, v_rel from ins;

      insert into saude.news_collect_log (source_id, http_status, items_read, items_new, items_relevant) values (s.id, v_status, v_read, v_new, v_rel);
      v_tot_new := v_tot_new + v_new; v_tot_rel := v_tot_rel + v_rel;
    exception when others then
      insert into saude.news_collect_log (source_id, http_status, items_read, error) values (s.id, v_status, v_read, sqlerrm);
      v_falhas := v_falhas + 1;
    end;
  end loop;

  -- o que não passou no filtro só serve para ajustar as palavras: fica 30 dias. O registro de leituras fica 60.
  delete from saude.news_item where not relevant and collected_at < now() - interval '30 days';
  delete from saude.news_collect_log where ran_at < now() - interval '60 days';

  return format('%s novas, %s relevantes, %s fontes com falha', v_tot_new, v_tot_rel, v_falhas);
end;
$fn$;

revoke execute on function saude.news_clean(text), saude.news_date(text), saude.collect_news() from public, anon, authenticated;

-- Fontes conferidas em 2026-12-04: o feed respondia e trazia itens da semana.
-- Ficaram de fora, por não terem feed utilizável nessa data: SESACRE (último item de 2020), Ministério da Saúde (feed sem notícias),
-- MPAC e TJAC (erro 500), MPF-AC e TCE-AC (sem feed), Juruá Online (sem feed), ac24horas/saúde e AC Jornal (parados desde 2024).
insert into saude.news_source (id, name, kind, scope, feed_url, site_url, checked_on, note) values
  ('agencia-ac-saude', 'Agência de Notícias do Acre, editoria Saúde', 'oficial', 'saude_acre', 'https://agencia.ac.gov.br/categoria/saude/feed/', 'https://agencia.ac.gov.br/', '2026-12-04', 'Governo do Estado'),
  ('pmrb',             'Prefeitura de Rio Branco',                    'oficial', 'acre', 'https://www.riobranco.ac.gov.br/feed/', 'https://www.riobranco.ac.gov.br/', '2026-12-04', 'O feed só de saúde estava parado desde 2026-11-20'),
  ('aleac',            'Assembleia Legislativa do Acre',              'controle', 'acre', 'https://www.al.ac.leg.br/?feed=rss2', 'https://www.al.ac.leg.br/', '2026-12-04', null),
  ('g1-ac',            'G1 Acre',                                     'imprensa', 'acre', 'https://g1.globo.com/rss/g1/ac/acre/', 'https://g1.globo.com/ac/acre/', '2026-12-04', null),
  ('ac24horas',        'ac24horas',                                   'imprensa', 'acre', 'https://ac24horas.com/feed/', 'https://ac24horas.com/', '2026-12-04', '20 itens cobriam 2 horas: pode perder itens entre leituras'),
  ('agazeta',          'A Gazeta do Acre',                            'imprensa', 'acre', 'https://agazetadoacre.com/feed/', 'https://agazetadoacre.com/', '2026-12-04', null),
  ('contilnet',        'ContilNet Notícias',                          'imprensa', 'acre', 'https://contilnetnoticias.com.br/feed/', 'https://contilnetnoticias.com.br/', '2026-12-04', '10 itens cobriam menos de 1 hora: pode perder itens entre leituras'),
  ('juruaemtempo',     'Juruá em Tempo',                              'imprensa', 'acre', 'https://juruaemtempo.com.br/feed/', 'https://juruaemtempo.com.br/', '2026-12-04', 'Interior'),
  ('oaltoacre',        'O Alto Acre',                                 'imprensa', 'acre', 'https://oaltoacre.com/feed/', 'https://oaltoacre.com/', '2026-12-04', 'Interior'),
  ('noticiasdahora',   'Notícias da Hora',                            'imprensa', 'acre', 'https://www.noticiasdahora.com.br/feed/', 'https://noticiasdahora.com.br/', '2026-12-04', null),
  ('yaconews',         'Yaco News',                                   'imprensa', 'acre', 'https://yaconews.com/feed/', 'https://yaconews.com/', '2026-12-04', 'Interior'),
  ('agenciabrasil-saude', 'Agência Brasil, editoria Saúde',           'nacional', 'saude', 'https://agenciabrasil.ebc.com.br/rss/saude/feed.xml', 'https://agenciabrasil.ebc.com.br/saude', '2026-12-04', null),
  ('fiocruz',          'Agência Fiocruz de Notícias',                 'nacional', 'saude', 'https://agencia.fiocruz.br/rss.xml', 'https://agencia.fiocruz.br/', '2026-12-04', null),
  ('g1-saude',         'G1 Saúde',                                    'nacional', 'saude', 'https://g1.globo.com/rss/g1/saude/', 'https://g1.globo.com/saude/', '2026-12-04', null);

-- A cada 30 minutos. Repetir não duplica (o endereço da notícia é único).
select cron.schedule('coleta-noticias', '*/30 * * * *', $$select saude.collect_news()$$);
