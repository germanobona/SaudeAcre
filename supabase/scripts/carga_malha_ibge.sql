-- Carrega os limites municipais do Acre a partir da API de malhas do IBGE (v3).
-- Pode ser reexecutado: sobrescreve a geometria dos 22 municípios.
with resp as (
  select content::jsonb as body
  from extensions.http_get(
    'https://servicodados.ibge.gov.br/api/v3/malhas/estados/12?formato=application/vnd.geo%2Bjson&intrarregiao=municipio&qualidade=maxima')
  where status = 200
), feat as (
  select f -> 'properties' ->> 'codarea' as ibge_code,
         extensions.st_multi(extensions.st_setsrid(extensions.st_geomfromgeojson(f -> 'geometry'), 4326)) as geom
  from resp, jsonb_array_elements(body -> 'features') f
)
update saude.municipality m
set geom = feat.geom,
    geom_source = 'IBGE API malhas v3, qualidade maxima, consulta ' || current_date
from feat
where feat.ibge_code = m.ibge_code;
