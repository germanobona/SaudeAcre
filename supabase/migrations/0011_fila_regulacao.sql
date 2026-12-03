-- Fila de regulação ambulatorial: retratos dos indicadores publicados pela SESACRE (AC-FILA).
-- A fonte publica só agregados; cada retrato é identificado pela data de atualização informada na página.
-- Unidade: registro na fila (solicitação), não pessoa.

create table saude.regulation_queue_snapshot (
  updated_at_source   timestamp primary key,     -- "Última atualização" exibida na página
  consulted_on        date not null,
  url                 text not null,
  sha256_html         text not null,
  total               integer not null,
  media_espera_dias   numeric not null,
  mediana_espera_dias numeric not null,
  tempo_maximo_dias   integer not null
);

-- Quebras do total. dimension: risco, procedimento (15 maiores), municipio (15 maiores; key = código IBGE),
-- regional (como a fonte agrupa), sexo, faixa_etaria, mes (key = AAAA-MM; quantidade = "novas" no mês).
create table saude.regulation_queue_breakdown (
  updated_at_source timestamp not null references saude.regulation_queue_snapshot on delete cascade,
  dimension         text not null check (dimension in ('risco', 'procedimento', 'municipio', 'regional', 'sexo', 'faixa_etaria', 'mes')),
  key               text not null,
  label             text not null,
  quantidade        integer not null,
  percentual        numeric,
  media_espera_dias numeric,
  extra             jsonb,
  primary key (updated_at_source, dimension, key)
);

-- Movimentação. periodo: dia, semana, mes (rótulos da fonte); risco = '' para o total do período.
create table saude.regulation_queue_flow (
  updated_at_source timestamp not null references saude.regulation_queue_snapshot on delete cascade,
  periodo           text not null check (periodo in ('dia', 'semana', 'mes')),
  risco             text not null default '',
  entraram          integer not null,
  sairam            integer not null,
  primary key (updated_at_source, periodo, risco)
);

revoke all on saude.regulation_queue_snapshot, saude.regulation_queue_breakdown, saude.regulation_queue_flow from anon, authenticated;
