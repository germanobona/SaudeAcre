-- Permite chamar cnes_promote mais de uma vez na mesma transação.
create or replace function saude.cnes_promote(p_run_id bigint, p_snapshot_date date)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  v_rows integer;
begin
  drop table if exists pg_temp._cnes;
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

revoke execute on function saude.cnes_promote(bigint, date) from public, anon, authenticated;
