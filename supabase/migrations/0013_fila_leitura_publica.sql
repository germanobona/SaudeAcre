-- Leitura pública do retrato mais recente da fila de regulação (AC-FILA), para o painel.
-- Devolve só os agregados que a SESACRE já publica, no mesmo formato de dados/fila_regulacao_*.json.
-- As tabelas do esquema saude continuam fechadas; a função é a única porta, e só de leitura.
-- "consulta" é a data (hora do Acre) da última coleta que leu a fonte sem erro.
create or replace function public.fila_regulacao()
returns jsonb
language sql stable security definer set search_path = ''
as $$
  with s as (select * from saude.regulation_queue_snapshot order by updated_at_source desc limit 1),
  b as (select b.* from saude.regulation_queue_breakdown b join s using (updated_at_source)),
  f as (select f.* from saude.regulation_queue_flow f join s using (updated_at_source))
  select jsonb_build_object(
    'fonte', 'SESACRE, Observatório em Saúde, Portal de Regulação SUS, Indicadores da Regulação',
    'url', s.url,
    'atualizado_na_fonte', to_char(s.updated_at_source, 'YYYY-MM-DD"T"HH24:MI'),
    'consulta', to_char(greatest(s.consulted_on, coalesce((select (max(ran_at) at time zone 'America/Rio_Branco')::date
        from saude.regulation_queue_collect_log where error is null and http_status = 200), s.consulted_on)), 'YYYY-MM-DD'),
    'total', s.total, 'media_espera_dias', s.media_espera_dias, 'mediana_espera_dias', s.mediana_espera_dias, 'tempo_maximo_dias', s.tempo_maximo_dias,
    'movimentacao', (select jsonb_object_agg(t.periodo, jsonb_build_object('entraram', t.entraram, 'sairam', t.sairam, 'saldo', t.entraram - t.sairam,
        'por_risco', coalesce((select jsonb_agg(jsonb_build_object('risco', r.risco, 'entraram', r.entraram, 'sairam', r.sairam)) from f r where r.periodo = t.periodo and r.risco <> ''), '[]'::jsonb)))
      from f t where t.risco = ''),
    'risco', (select jsonb_agg(jsonb_build_object('classificacao_risco', key, 'quantidade', quantidade, 'percentual', percentual, 'media_espera_dias', media_espera_dias)) from b where dimension = 'risco'),
    'procedimentos', (select jsonb_agg(jsonb_build_object('descricao_procedimento', label, 'quantidade', quantidade, 'media_espera_dias', media_espera_dias) order by quantidade desc) from b where dimension = 'procedimento'),
    'temporal', (select jsonb_agg(jsonb_build_object('ano_mes', key, 'quantidade_novas', quantidade, 'quantidade_acumulada', (extra->>'quantidade_acumulada')::int, 'media_espera_dias', media_espera_dias) order by key) from b where dimension = 'mes'),
    'municipios', (select jsonb_agg(jsonb_build_object('municipio', label, 'municipio_cod_ibge', key, 'regional_saude', extra->>'regional_na_fonte', 'quantidade', quantidade, 'media_espera_dias', media_espera_dias) order by quantidade desc) from b where dimension = 'municipio'),
    'regionais', (select jsonb_agg(jsonb_build_object('regional', label, 'quantidade', quantidade, 'media_espera_dias', media_espera_dias) order by quantidade desc) from b where dimension = 'regional'),
    'sexo', (select jsonb_agg(jsonb_build_object('sexo', label, 'quantidade', quantidade, 'percentual', percentual) order by quantidade desc) from b where dimension = 'sexo'),
    'faixa', (select jsonb_agg(jsonb_build_object('faixa_etaria', label, 'quantidade', quantidade, 'percentual', percentual, 'media_espera_dias', media_espera_dias)) from b where dimension = 'faixa_etaria'))
  from s;
$$;
revoke all on function public.fila_regulacao() from public, authenticated;
grant execute on function public.fila_regulacao() to anon;
