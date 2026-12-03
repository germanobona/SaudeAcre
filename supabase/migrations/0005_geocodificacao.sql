-- Pontos obtidos por geocodificação do endereço cadastrado, para estabelecimentos cuja
-- coordenada do CNES é inválida. O ponto do cadastro continua intacto em facility_snapshot.

create table saude.facility_geocode (
  cnes        text primary key references saude.facility,
  geom        extensions.geometry(Point, 4326) not null,
  precisao    text not null check (precisao in ('numero', 'rua')),  -- 'rua' = ponto representativo da via
  servico     text not null,
  consulta    text not null,   -- texto enviado ao serviço
  osm_ref     text,
  rotulo      text,            -- endereço devolvido pelo serviço
  geocoded_on date not null
);
create index on saude.facility_geocode using gist (geom);

-- Ponto a usar no mapa: o do cadastro quando válido; senão o geocodificado; senão nenhum.
create view saude.facility_point with (security_invoker = true) as
select fs.cnes, fs.snapshot_date, fs.municipality_code, fs.nome_fantasia,
       fs.coord_status, fs.coord_issue,
       case when fs.coord_status = 'ok' then fs.geom else g.geom end as geom,
       case when fs.coord_status = 'ok' then 'cadastro'
            when g.cnes is not null then 'geocodificacao' end as point_source,
       case when fs.coord_status <> 'ok' then g.precisao end as geocode_precisao
from saude.facility_snapshot fs
left join saude.facility_geocode g on g.cnes = fs.cnes
where fs.snapshot_date = (select max(snapshot_date) from saude.facility_snapshot);

revoke all on saude.facility_geocode, saude.facility_point from anon, authenticated;
