-- População residente por município (denominador de taxas). Fonte: IBGE, API de agregados (SIDRA).
-- 'estimativa' = agregado 6579, variável 9324; 'censo' = agregado 4709, variável 93.
create table saude.municipality_population (
  ibge_code    text not null references saude.municipality,
  year         integer not null,
  kind         text not null check (kind in ('estimativa', 'censo')),
  population   integer not null check (population >= 0),
  reference    text not null,
  consulted_on date not null,
  primary key (ibge_code, year, kind)
);
revoke all on saude.municipality_population from anon, authenticated;
