-- Pontos de fonte local (prefeitura) adotados no lugar do cadastro quando a coordenada do CNES
-- é inválida ou diverge muito do endereço. O ponto do cadastro continua intacto em facility_snapshot.

create table saude.facility_point_local (
  cnes              text primary key references saude.facility,
  geom              extensions.geometry(Point, 4326) not null,
  fonte             text not null,
  url               text not null,
  nome_na_fonte     text not null,
  endereco_na_fonte text,
  casado_por        text not null check (casado_por in ('nome', 'endereco')),
  dist_cadastro_m   integer,          -- distância até a coordenada do cadastro; nula quando o cadastro não tem coordenada
  motivo            text not null,
  consulted_on      date not null
);
create index on saude.facility_point_local using gist (geom);

-- Ponto a usar no mapa: o da fonte local quando adotado; senão o do cadastro quando válido; senão o geocodificado.
create or replace view saude.facility_point with (security_invoker = true) as
select fs.cnes, fs.snapshot_date, fs.municipality_code, fs.nome_fantasia,
       fs.coord_status, fs.coord_issue,
       case when l.cnes is not null then l.geom when fs.coord_status = 'ok' then fs.geom else g.geom end as geom,
       case when l.cnes is not null then 'prefeitura'
            when fs.coord_status = 'ok' then 'cadastro'
            when g.cnes is not null then 'geocodificacao' end as point_source,
       case when l.cnes is null and fs.coord_status <> 'ok' then g.precisao end as geocode_precisao
from saude.facility_snapshot fs
left join saude.facility_geocode g on g.cnes = fs.cnes
left join saude.facility_point_local l on l.cnes = fs.cnes
where fs.snapshot_date = (select max(snapshot_date) from saude.facility_snapshot);

revoke all on saude.facility_point_local, saude.facility_point from anon, authenticated;
