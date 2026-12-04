-- Classificação das notícias: o que cada uma trata, onde, e que tipo de situação é.
-- A classificação é feita por modelo de linguagem, sob demanda, só sobre título e trecho já gravados.
-- Cada rodada fica registrada em news_classify_run com o volume de texto lido e escrito, para acompanhar o consumo.

create table saude.news_classify_run (
  id           bigint generated always as identity primary key,
  ran_at       timestamptz not null default now(),
  model        text not null,
  items        integer not null,
  input_chars  integer not null,  -- caracteres de título e trecho lidos
  output_chars integer not null,  -- caracteres gravados na classificação
  note         text
);

create table saude.news_classification (
  item_id       bigint primary key references saude.news_item on delete cascade,
  run_id        bigint not null references saude.news_classify_run,
  is_health     boolean not null,  -- false: passou no filtro de palavras mas não trata de saúde (crime, acidente, citação de passagem)
  themes        text[] not null default '{}',  -- o primeiro é o principal
  situation     text,
  geo_scope     text,
  summary       text,              -- resumo próprio, uma frase
  facilities    text[] not null default '{}',  -- unidades citadas, como escritas na notícia (ainda sem ligação com o CNES)
  claims        jsonb not null default '[]',   -- números alegados pela fonte: [{"o_que": ..., "valor": ...}]; não são indicadores do painel
  event         text,              -- rótulo comum a notícias sobre o mesmo fato
  classified_at timestamptz not null default now(),
  check (themes <@ array['arboviroses_malaria', 'imunizacao', 'doencas_transmissiveis', 'doencas_cronicas', 'saude_indigena', 'materno_infantil',
                         'saude_mental', 'hospitais_urgencia', 'atencao_basica', 'atencao_especializada', 'tfd_regulacao', 'clima_ambiente',
                         'fronteira_migracao', 'gestao_financiamento', 'vigilancia_sanitaria', 'outros']),
  check (situation in ('surto_alerta', 'dado_epidemiologico', 'falta_insumo_profissional', 'obra_equipamento', 'servico_ofertado', 'fila_regulacao',
                       'financiamento', 'fiscalizacao_denuncia', 'decisao_judicial', 'campanha_prevencao', 'gestao_pessoal', 'caso_individual', 'outro')),
  check (geo_scope in ('municipal', 'regional', 'estadual', 'nacional', 'fora_do_acre')),
  check (not is_health or (cardinality(themes) between 1 and 3 and situation is not null and geo_scope is not null and summary is not null))
);
create index news_classification_event_idx on saude.news_classification (event) where event is not null;

create table saude.news_item_municipality (
  item_id   bigint not null references saude.news_item on delete cascade,
  ibge_code text not null references saude.municipality,
  primary key (item_id, ibge_code)
);

alter table saude.news_classify_run enable row level security;
alter table saude.news_classification enable row level security;
alter table saude.news_item_municipality enable row level security;
revoke all on saude.news_classify_run, saude.news_classification, saude.news_item_municipality from anon, authenticated;

-- Correção da coleta: a extensão http desiste da conexão em 1 segundo por padrão, e o Notícias da Hora falhou duas vezes por isso.
do $do$
begin
  execute replace(pg_get_functiondef('saude.collect_news()'::regprocedure),
    $a$perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8');$a$,
    $a$perform extensions.http_set_curlopt('CURLOPT_TIMEOUT', '8'); perform extensions.http_set_curlopt('CURLOPT_CONNECTTIMEOUT', '5');$a$);
end
$do$;

-- Correção da coleta: o feed da Prefeitura de Rio Branco fecha o trecho com "<p>The post ... first appeared on ...", que não era retirado.
do $do$
begin
  execute replace(pg_get_functiondef('saude.collect_news()'::regprocedure),
    $a$'\s*(The post|O post) .* (appeared first on|apareceu primeiro em) .*$'$a$,
    $a$'\s*(<p>)?(The post|O post) .* (appeared first on|first appeared on|apareceu primeiro em) .*$'$a$);
end
$do$;
update saude.news_item set excerpt = regexp_replace(excerpt, '\s*(<p>)?(The post|O post) .* (appeared first on|first appeared on|apareceu primeiro em) .*$', '') where excerpt ~ 'first appeared on';
