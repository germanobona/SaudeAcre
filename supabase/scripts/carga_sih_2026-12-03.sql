-- Carga dos agregados do SIH a partir de dados/sih_ac_agregado.json, na versão do commit 9cdf0af do repositório público.
-- Repetir a carga não duplica: as chaves primárias seguram e os valores são regravados.
with j as (select content::jsonb d from extensions.http_get('https://raw.githubusercontent.com/germanobona/SaudeAcre/9cdf0af/dados/sih_ac_agregado.json')),
f as (insert into saude.hospital_admission_flow
  select x->>0, x->>1, x->>2, x->>3, (x->>4)::int, (x->>5)::int, (x->>6)::numeric, (x->>7)::int, (d->>'consulta')::date
  from j, jsonb_array_elements(d->'fluxo') x
  on conflict (competencia, munic_res, cnes, munic_mov) do update set aih = excluded.aih, dias = excluded.dias, valor = excluded.valor, obitos = excluded.obitos, consulted_on = excluded.consulted_on
  returning 1),
c as (insert into saude.hospital_admission_chapter
  select '202508', '202607', x->>0, x->>1, (x->>2)::int, (x->>3)::int, (d->>'consulta')::date
  from j, jsonb_array_elements(d->'capitulo') x
  on conflict (periodo_inicio, periodo_fim, munic_res, capitulo_cid10) do update set aih = excluded.aih, obitos = excluded.obitos
  returning 1),
a as (insert into saude.hospital_admission_file
  select x->>'arquivo', (x->>'registros')::int, x->>'sha256', (d->>'consulta')::date from j, jsonb_array_elements(d->'arquivos') x
  on conflict (arquivo) do update set registros = excluded.registros, sha256 = excluded.sha256
  returning 1)
select (select count(*) from f) fluxo, (select count(*) from c) capitulo, (select count(*) from a) arquivos;
