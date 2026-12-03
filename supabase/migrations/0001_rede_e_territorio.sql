-- Fase 1 (rede e mapa): catálogo de fontes, território e cadastro CNES.
-- Tudo fica no esquema "saude", que não é exposto pela API pública do Supabase.

create extension if not exists postgis with schema extensions;
create extension if not exists http with schema extensions;

create schema if not exists saude;

create table saude.source (
  id   text primary key,
  name text not null,
  url  text not null
);

create table saude.ingest_run (
  id           bigint generated always as identity primary key,
  source_id    text not null references saude.source,
  started_at   timestamptz not null default now(),
  finished_at  timestamptz,
  status       text not null default 'running' check (status in ('running', 'ok', 'failed')),
  params       jsonb,
  row_count    integer,
  content_hash text,
  error        text
);
create index on saude.ingest_run (source_id);

create table saude.municipality (
  ibge_code   text primary key check (ibge_code ~ '^\d{7}$'),
  -- BR-CNES-API usa o código municipal de 6 dígitos (sem o verificador).
  ibge_code6  text generated always as (left(ibge_code, 6)) stored unique,
  name        text not null,
  uf_code     text not null check (uf_code ~ '^\d{2}$'),
  geom        extensions.geometry(MultiPolygon, 4326),
  geom_source text
);
create index on saude.municipality using gist (geom);

create table saude.health_region (
  id   text primary key,
  name text not null unique
);

create table saude.municipality_health_region (
  ibge_code  text not null references saude.municipality,
  region_id  text not null references saude.health_region,
  reference  text not null,          -- documento que sustenta o vínculo
  valid_from date,                   -- null = vigência ainda não confirmada em ato oficial
  valid_to   date,
  primary key (ibge_code, reference)
);
create index on saude.municipality_health_region (region_id);

-- Resposta bruta da API, página a página, para auditoria e reprocessamento.
create table saude.cnes_api_page (
  run_id      bigint not null references saude.ingest_run on delete cascade,
  page_offset integer not null,
  payload     jsonb not null,
  fetched_at  timestamptz not null default now(),
  primary key (run_id, page_offset)
);

create table saude.facility (
  cnes       text primary key check (cnes ~ '^\d{7}$'),
  first_seen date not null,
  last_seen  date not null
);

create table saude.facility_snapshot (
  cnes                    text not null references saude.facility,
  snapshot_date           date not null,
  run_id                  bigint not null references saude.ingest_run,
  municipality_code       text references saude.municipality,
  nome_fantasia           text,
  razao_social            text,
  tipo_unidade_codigo     text,
  tipo_gestao             text,
  esfera_administrativa   text,
  natureza_juridica       text,
  atende_sus_ambulatorial text,
  motivo_desabilitacao    text,
  endereco                text,
  numero                  text,
  bairro                  text,
  cep                     text,
  lat_original            double precision,
  lon_original            double precision,
  geom                    extensions.geometry(Point, 4326),
  point_source            text,   -- 'cadastro' | 'geocodificacao' | 'confirmacao_local'
  coord_status            text not null check (coord_status in ('ok', 'ausente', 'zero', 'fora_do_municipio', 'municipio_sem_malha')),
  data_atualizacao_fonte  date,
  raw                     jsonb not null,
  primary key (cnes, snapshot_date)
);
create index on saude.facility_snapshot (municipality_code);
create index on saude.facility_snapshot (run_id);
create index on saude.facility_snapshot using gist (geom);

-- Busca n páginas de BR-CNES-API para a UF 12 a partir de um offset.
-- Devolve o próximo offset, ou null quando a última página foi alcançada.
create function saude.cnes_fetch_pages(p_run_id bigint, p_from_offset integer, p_pages integer)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  v_offset integer := p_from_offset;
  v_resp   extensions.http_response;
  v_body   jsonb;
  v_count  integer;
begin
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '30');
  for i in 1..p_pages loop
    v_resp := extensions.http_get(
      'https://apidadosabertos.saude.gov.br/cnes/estabelecimentos?codigo_uf=12&limit=20&offset=' || v_offset);
    if v_resp.status <> 200 then
      raise exception 'BR-CNES-API devolveu HTTP % no offset %', v_resp.status, v_offset;
    end if;
    v_body  := v_resp.content::jsonb;
    v_count := jsonb_array_length(v_body -> 'estabelecimentos');
    insert into saude.cnes_api_page (run_id, page_offset, payload)
    values (p_run_id, v_offset, v_body)
    on conflict (run_id, page_offset) do update set payload = excluded.payload, fetched_at = now();
    if v_count < 20 then
      return null;
    end if;
    v_offset := v_offset + 20;
  end loop;
  return v_offset;
end;
$$;

-- Promove as páginas brutas de uma execução para facility / facility_snapshot.
-- Repetir a chamada (ou outra execução no mesmo dia) atualiza em vez de duplicar.
create function saude.cnes_promote(p_run_id bigint, p_snapshot_date date)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  v_rows integer;
begin
  create temp table _cnes on commit drop as
  select distinct on (cnes) *
  from (
    select lpad(e ->> 'codigo_cnes', 7, '0') as cnes, e
    from saude.cnes_api_page p, jsonb_array_elements(p.payload -> 'estabelecimentos') e
    where p.run_id = p_run_id
  ) s
  order by cnes;

  insert into saude.facility (cnes, first_seen, last_seen)
  select cnes, p_snapshot_date, p_snapshot_date from _cnes
  on conflict (cnes) do update
    set first_seen = least(saude.facility.first_seen, excluded.first_seen),
        last_seen  = greatest(saude.facility.last_seen, excluded.last_seen);

  insert into saude.facility_snapshot (
    cnes, snapshot_date, run_id, municipality_code, nome_fantasia, razao_social,
    tipo_unidade_codigo, tipo_gestao, esfera_administrativa, natureza_juridica,
    atende_sus_ambulatorial, motivo_desabilitacao, endereco, numero, bairro, cep,
    lat_original, lon_original, geom, point_source, coord_status, data_atualizacao_fonte, raw)
  select
    c.cnes, p_snapshot_date, p_run_id, m.ibge_code,
    c.e ->> 'nome_fantasia', c.e ->> 'nome_razao_social',
    c.e ->> 'codigo_tipo_unidade', c.e ->> 'tipo_gestao',
    c.e ->> 'descricao_esfera_administrativa', c.e ->> 'descricao_natureza_juridica_estabelecimento',
    c.e ->> 'estabelecimento_faz_atendimento_ambulatorial_sus',
    nullif(c.e ->> 'codigo_motivo_desabilitacao_estabelecimento', ''),
    c.e ->> 'endereco_estabelecimento', c.e ->> 'numero_estabelecimento',
    c.e ->> 'bairro_estabelecimento', c.e ->> 'codigo_cep_estabelecimento',
    x.lat, x.lon, x.pt,
    case when x.pt is not null then 'cadastro' end,
    case
      when x.lat is null or x.lon is null then 'ausente'
      when x.lat = 0 or x.lon = 0 then 'zero'
      when m.geom is null then 'municipio_sem_malha'
      when extensions.st_covers(m.geom, x.pt) then 'ok'
      else 'fora_do_municipio'
    end,
    (c.e ->> 'data_atualizacao')::date,
    c.e
  from _cnes c
  left join saude.municipality m on m.ibge_code6 = c.e ->> 'codigo_municipio'
  cross join lateral (
    select la as lat, lo as lon,
           case when la is not null and lo is not null and la <> 0 and lo <> 0
                 and la between -90 and 90 and lo between -180 and 180
                then extensions.st_setsrid(extensions.st_makepoint(lo, la), 4326) end as pt
    from (select (c.e ->> 'latitude_estabelecimento_decimo_grau')::double precision as la,
                 (c.e ->> 'longitude_estabelecimento_decimo_grau')::double precision as lo) v
  ) x
  on conflict (cnes, snapshot_date) do update set
    run_id = excluded.run_id, municipality_code = excluded.municipality_code,
    nome_fantasia = excluded.nome_fantasia, razao_social = excluded.razao_social,
    tipo_unidade_codigo = excluded.tipo_unidade_codigo, tipo_gestao = excluded.tipo_gestao,
    esfera_administrativa = excluded.esfera_administrativa, natureza_juridica = excluded.natureza_juridica,
    atende_sus_ambulatorial = excluded.atende_sus_ambulatorial, motivo_desabilitacao = excluded.motivo_desabilitacao,
    endereco = excluded.endereco, numero = excluded.numero, bairro = excluded.bairro, cep = excluded.cep,
    lat_original = excluded.lat_original, lon_original = excluded.lon_original, geom = excluded.geom,
    point_source = excluded.point_source, coord_status = excluded.coord_status,
    data_atualizacao_fonte = excluded.data_atualizacao_fonte, raw = excluded.raw;

  get diagnostics v_rows = row_count;

  update saude.ingest_run
  set status = 'ok', finished_at = now(), row_count = v_rows,
      content_hash = (select md5(string_agg(e::text, '' order by cnes)) from _cnes)
  where id = p_run_id;

  return v_rows;
end;
$$;

revoke all on schema saude from anon, authenticated;
revoke execute on all functions in schema saude from public, anon, authenticated;
