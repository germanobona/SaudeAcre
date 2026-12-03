-- Qualidade das coordenadas do CNES:
-- 1) pontos a até 1 km do limite do município declarado passam a 'ok' (a distância fica registrada);
-- 2) pontos fora do município recebem um motivo em coord_issue.
-- Os valores originais (lat_original, lon_original, geom) não são alterados.

alter table saude.facility_snapshot
  add column dist_municipio_m numeric,   -- 0 = dentro do limite; null = sem ponto
  add column coord_issue text check (coord_issue in (
    'decimais_repetidos', 'longitude_1_grau', 'ponto_distante_do_endereco', 'rural_a_confirmar', 'a_investigar'));

-- Classificações que dependem de leitura humana (endereço x ponto) e não de regra automática.
create table saude.facility_coord_review (
  cnes        text primary key references saude.facility,
  coord_issue text not null check (coord_issue in ('ponto_distante_do_endereco', 'rural_a_confirmar')),
  note        text,
  reviewed_on date not null
);

insert into saude.facility_coord_review (cnes, coord_issue, note, reviewed_on)
select cnes, issue, 'Leitura do endereço cadastrado x ponto x malha IBGE; sem conferência em fonte externa.', date '2026-12-03'
from (values
  ('5171814', 'ponto_distante_do_endereco'), ('6925170', 'ponto_distante_do_endereco'),
  ('9890777', 'ponto_distante_do_endereco'), ('4259882', 'ponto_distante_do_endereco'),
  ('8114900', 'ponto_distante_do_endereco'), ('0931977', 'ponto_distante_do_endereco'),
  ('5632013', 'ponto_distante_do_endereco'), ('3567923', 'ponto_distante_do_endereco'),
  ('4277813', 'ponto_distante_do_endereco'), ('2841096', 'ponto_distante_do_endereco'),
  ('4813391', 'ponto_distante_do_endereco'),
  ('4665627', 'rural_a_confirmar'), ('6992811', 'rural_a_confirmar'), ('2000555', 'rural_a_confirmar'),
  ('7560591', 'rural_a_confirmar'), ('3591018', 'rural_a_confirmar'), ('7617437', 'rural_a_confirmar')
) v(cnes, issue);

create function saude.cnes_classify_coords(p_snapshot_date date)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  v_rows integer;
begin
  update saude.facility_snapshot fs
  set dist_municipio_m = c.dist,
      coord_status = case when c.dist <= 1000 then 'ok' else 'fora_do_municipio' end,
      coord_issue = case when c.dist <= 1000 then null else c.issue end
  from (
    select s.cnes,
           round(extensions.st_distance(s.geom::extensions.geography, m.geom::extensions.geography)::numeric, 1) as dist,
           case
             when abs((abs(s.lat_original) - floor(abs(s.lat_original)))
                    - (abs(s.lon_original) - floor(abs(s.lon_original)))) < 0.001 then 'decimais_repetidos'
             when extensions.st_covers(m.geom,
                    extensions.st_setsrid(extensions.st_makepoint(s.lon_original + 1, s.lat_original), 4326)) then 'longitude_1_grau'
             else coalesce(r.coord_issue, 'a_investigar')
           end as issue
    from saude.facility_snapshot s
    join saude.municipality m on m.ibge_code = s.municipality_code
    left join saude.facility_coord_review r on r.cnes = s.cnes
    where s.snapshot_date = p_snapshot_date and s.geom is not null and m.geom is not null
  ) c
  where fs.cnes = c.cnes and fs.snapshot_date = p_snapshot_date;
  get diagnostics v_rows = row_count;
  return v_rows;
end;
$$;

-- cnes_promote passa a classificar as coordenadas ao final de cada promoção.
alter function saude.cnes_promote(bigint, date) rename to cnes_promote_base;

create function saude.cnes_promote(p_run_id bigint, p_snapshot_date date)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  v_rows integer;
begin
  v_rows := saude.cnes_promote_base(p_run_id, p_snapshot_date);
  perform saude.cnes_classify_coords(p_snapshot_date);
  return v_rows;
end;
$$;

revoke all on saude.facility_coord_review from anon, authenticated;
revoke execute on all functions in schema saude from public, anon, authenticated;
