-- Coleta automática diária da fila de regulação (AC-FILA), feita pelo próprio banco.
-- Lê a página pública de indicadores, e grava um retrato novo só quando a "Última atualização" da fonte mudou.
-- Cada execução fica registrada em regulation_queue_collect_log, inclusive as que não trouxeram novidade ou falharam.

create extension if not exists http with schema extensions;
create extension if not exists pg_cron;

create table saude.regulation_queue_collect_log (
  id                bigint generated always as identity primary key,
  ran_at            timestamptz not null default now(),
  http_status       integer,
  updated_at_source timestamp,
  is_new            boolean not null default false,
  error             text
);

create or replace function saude.collect_regulation_queue() returns text
language plpgsql set search_path = '' as $fn$
declare
  v_url constant text := 'https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/';
  v_status integer; h text; t text; m text[]; ts timestamp; p record; k text[];
  v_total integer; v_soma integer;
begin
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '40');
  select r.status, r.content into v_status, h
    from extensions.http(('GET', v_url, array[extensions.http_header('User-Agent', 'Mozilla/5.0 (compatible; data-research)')], null, null)::extensions.http_request) r;
  if v_status is distinct from 200 or h is null then
    insert into saude.regulation_queue_collect_log (http_status, error) values (v_status, 'resposta diferente de 200');
    return 'falha http';
  end if;

  t := regexp_replace(h, '<script.*?</script>', '', 'g');
  t := regexp_replace(t, '<style.*?</style>', '', 'g');
  t := regexp_replace(regexp_replace(t, '<[^>]+>', ' ', 'g'), '\s+', ' ', 'g');
  m := regexp_match(t, 'Ultima atualizacao (\d\d)/(\d\d)/(\d{4}) (\d\d:\d\d) ([\d.]+) TOTAL NA FILA ([\d.]+) MEDIA DE ESPERA \(DIAS\) ([\d.]+) MEDIANA DE ESPERA \(DIAS\) ([\d.]+) TEMPO MAXIMO', 'i');
  if m is null then
    insert into saude.regulation_queue_collect_log (http_status, error) values (v_status, 'números de destaque não encontrados: o formato da página mudou');
    return 'formato mudou';
  end if;
  ts := (m[3] || '-' || m[2] || '-' || m[1] || ' ' || m[4])::timestamp;
  if exists (select 1 from saude.regulation_queue_snapshot s where s.updated_at_source = ts) then
    insert into saude.regulation_queue_collect_log (http_status, updated_at_source) values (v_status, ts);
    return 'sem novidade';
  end if;

  begin
    v_total := replace(m[5], '.', '')::integer;
    insert into saude.regulation_queue_snapshot values (ts, (now() at time zone 'America/Rio_Branco')::date, v_url,
      encode(sha256(convert_to(h, 'UTF8')), 'hex'), v_total, replace(m[6], '.', '')::numeric, replace(m[7], '.', '')::numeric, replace(m[8], '.', '')::integer);

    insert into saude.regulation_queue_breakdown (updated_at_source, dimension, key, label, quantidade, percentual, media_espera_dias, extra)
    select ts, d.dim, x ->> d.chave, x ->> coalesce(d.rotulo, d.chave), (x ->> d.qtd)::integer, (x ->> 'percentual')::numeric, (x ->> 'media_espera_dias')::numeric,
           case d.dim when 'municipio' then jsonb_build_object('regional_na_fonte', x ->> 'regional_saude')
                      when 'mes' then jsonb_build_object('quantidade_acumulada', (x ->> 'quantidade_acumulada')::integer) end
    from (values ('risco', 'risco', 'classificacao_risco', null, 'quantidade'),
                 ('procedimento', 'procedimentos', 'descricao_procedimento', null, 'quantidade'),
                 ('municipio', 'municipios', 'municipio_cod_ibge', 'municipio', 'quantidade'),
                 ('regional', 'regionais', 'regional', null, 'quantidade'),
                 ('sexo', 'sexo', 'sexo', null, 'quantidade'),
                 ('faixa_etaria', 'faixa', 'faixa_etaria', null, 'quantidade'),
                 ('mes', 'temporal', 'ano_mes', null, 'quantidade_novas')) d(dim, bloco, chave, rotulo, qtd),
         lateral jsonb_array_elements(((regexp_match(h, '<script id="data-' || d.bloco || '"[^>]*>([^<]*)</script>'))[1])::jsonb) x;  -- o JSON embutido não contém "<"

    for p in select * from (values ('dia', 'Ultimo Dia'), ('semana', 'Ultima Semana'), ('mes', 'Ultimo Mes')) v(periodo, rotulo) loop
      k := regexp_match(t, p.rotulo || ' ([\d.]+) Entraram ([\d.]+) Sairam (-?[\d.]+) Saldo Risco Entr\. Saida ((?:[A-Za-z]+ [\d.]+ [\d.]+ ?){1,6})', 'i');
      if k is null then raise exception 'movimentação (%) não encontrada', p.periodo; end if;
      insert into saude.regulation_queue_flow values (ts, p.periodo, '', replace(k[1], '.', '')::integer, replace(k[2], '.', '')::integer);
      insert into saude.regulation_queue_flow
      select ts, p.periodo, r[1], replace(r[2], '.', '')::integer, replace(r[3], '.', '')::integer
      from regexp_matches(k[4], '([A-Za-z]+) ([\d.]+) ([\d.]+)', 'g') r;
    end loop;

    -- conferência: as quebras completas têm de somar o total, senão nada é gravado
    for p in select b.dimension, sum(b.quantidade) as soma from saude.regulation_queue_breakdown b
             where b.updated_at_source = ts and b.dimension in ('risco', 'regional', 'sexo', 'faixa_etaria') group by 1 loop
      if p.soma <> v_total then raise exception 'quebra % soma %, total %', p.dimension, p.soma, v_total; end if;
    end loop;
    select count(*) into v_soma from saude.regulation_queue_breakdown b where b.updated_at_source = ts;
    if v_soma < 30 then raise exception 'poucas quebras lidas (%)', v_soma; end if;
  exception when others then
    insert into saude.regulation_queue_collect_log (http_status, updated_at_source, error) values (v_status, ts, sqlerrm);
    return 'erro: ' || sqlerrm;
  end;

  insert into saude.regulation_queue_collect_log (http_status, updated_at_source, is_new) values (v_status, ts, true);
  return 'retrato novo: ' || ts;
end;
$fn$;

revoke all on saude.regulation_queue_collect_log from anon, authenticated;
revoke execute on function saude.collect_regulation_queue() from public, anon, authenticated;

-- 10:00 e 16:00 UTC = 05:00 e 11:00 no Acre (a fonte tem informado atualização às 03:00). Repetir não duplica.
select cron.schedule('coleta-fila-regulacao', '0 10,16 * * *', $$select saude.collect_regulation_queue()$$);
