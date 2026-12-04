-- Duas fontes novas na coleta de notícias, conferidas em 2026-12-04:
-- Cosems-AC (feed só de saúde; último item de 2026-07-02) e o feed geral da Agência de Notícias do Acre,
-- para pegar notícia de saúde publicada fora da editoria Saúde. A editoria Saúde continua na coleta.

insert into saude.news_source (id, name, kind, scope, feed_url, site_url, checked_on, note) values
  ('cosems-ac',        'Cosems-AC',                             'oficial', 'saude_acre', 'https://cosemsac.org.br/feed/', 'https://cosemsac.org.br/informativo/noticias/', '2026-12-04', 'Conselho de Secretarias Municipais de Saúde do Acre; publica pouco'),
  ('agencia-ac-geral', 'Agência de Notícias do Acre, todas as editorias', 'oficial', 'acre', 'https://agencia.ac.gov.br/feed/', 'https://agencia.ac.gov.br/', '2026-12-04', 'Complementa a editoria Saúde; passa pelo filtro de palavras');

-- As fontes só de saúde são lidas primeiro: a mesma notícia aparece nos dois feeds da Agência,
-- e quem grava primeiro define se ela é relevante (na editoria Saúde, tudo é).
-- Com 16 fontes, o tempo por fonte cai de 8 para 7 segundos para caber no limite de 2 minutos do banco.
do $do$
begin
  execute replace(replace(replace(pg_get_functiondef('saude.collect_news()'::regprocedure),
    $a$where active order by id loop$a$, $a$where active order by scope <> 'saude_acre', id loop$a$),
    $a$'CURLOPT_TIMEOUT', '8'$a$, $a$'CURLOPT_TIMEOUT', '7'$a$),
    $a$-- 14 fontes x 8 s cabe$a$, $a$-- 16 fontes x 7 s cabe$a$);
end
$do$;
