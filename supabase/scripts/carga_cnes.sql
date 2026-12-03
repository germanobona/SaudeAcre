-- Carga do cadastro CNES do Acre (BR-CNES-API). Executar os passos em ordem.
-- Reexecutar no mesmo dia atualiza o snapshot do dia em vez de duplicar.

-- 1. Abre a execução e busca as primeiras 40 páginas; anote o id e o próximo offset.
with r as (
  insert into saude.ingest_run (source_id, params)
  values ('BR-CNES-API', '{"codigo_uf":"12","limit":20}')
  returning id
)
select id, saude.cnes_fetch_pages(id, 0, 40) as proximo_offset from r;

-- 2. Repita até devolver null (troque :run_id e :offset pelos valores do passo anterior).
-- select saude.cnes_fetch_pages(:run_id, :offset, 80) as proximo_offset;

-- 3. Promove para facility / facility_snapshot.
-- select saude.cnes_promote(:run_id, current_date);
