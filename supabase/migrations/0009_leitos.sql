-- Leitos por estabelecimento e competência (AAAAMM). Fonte: Portal de Dados Abertos do SUS,
-- conjunto "Hospitais e Leitos" (CNES), arquivo anual Leitos_csv_AAAA.zip. Unidade: leitos.
create table saude.facility_beds (
  cnes                text not null references saude.facility,
  competencia         text not null check (competencia ~ '^\d{6}$'),
  leitos_existentes   integer not null,
  leitos_sus          integer not null,
  uti_total           integer not null,
  uti_total_sus       integer not null,
  uti_adulto          integer not null,
  uti_adulto_sus      integer not null,
  uti_pediatrico      integer not null,
  uti_pediatrico_sus  integer not null,
  uti_neonatal        integer not null,
  uti_neonatal_sus    integer not null,
  uti_queimado        integer not null,
  uti_queimado_sus    integer not null,
  uti_coronariana     integer not null,
  uti_coronariana_sus integer not null,
  primary key (cnes, competencia)
);
revoke all on saude.facility_beds from anon, authenticated;
