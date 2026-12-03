-- Internações hospitalares do SUS (BR-SIH): agregados da AIH reduzida (arquivos RDAC do DATASUS).
-- Unidade: AIH aprovada, processada pelos gestores do Acre. Nenhum registro individual é guardado.
-- competencia = mês de processamento (AAAAMM); munic_res e munic_mov = código IBGE de 6 dígitos, como na fonte.
create table saude.hospital_admission_flow (
  competencia  text not null check (competencia ~ '^\d{6}$'),
  munic_res    text not null,   -- município de residência
  cnes         text not null,   -- hospital
  munic_mov    text not null,   -- município do hospital
  aih          integer not null,
  dias         integer not null,          -- soma dos dias de permanência
  valor        numeric(14,2) not null,    -- soma do valor total das AIH, em reais
  obitos       integer not null,
  consulted_on date not null,
  primary key (competencia, munic_res, cnes, munic_mov)
);
-- Por capítulo da CID-10 do diagnóstico principal, somando o período carregado.
create table saude.hospital_admission_chapter (
  periodo_inicio text not null,
  periodo_fim    text not null,
  munic_res      text not null,
  capitulo_cid10 text not null,
  aih            integer not null,
  obitos         integer not null,
  consulted_on   date not null,
  primary key (periodo_inicio, periodo_fim, munic_res, capitulo_cid10)
);
create table saude.hospital_admission_file (
  arquivo text primary key, registros integer not null, sha256 text not null, consulted_on date not null
);
alter table saude.hospital_admission_flow enable row level security;
alter table saude.hospital_admission_chapter enable row level security;
alter table saude.hospital_admission_file enable row level security;
revoke all on saude.hospital_admission_flow, saude.hospital_admission_chapter, saude.hospital_admission_file from anon, authenticated;
