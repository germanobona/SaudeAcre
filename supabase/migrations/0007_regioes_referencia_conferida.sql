-- Vínculo município -> região de saúde conferido em 2026-12-03 nos documentos do PRI (AC-PRI):
-- "Análise da Situação de Saúde" de cada região, página que lista os municípios.
-- PDFs e hashes em dados/pri/. O ato da CIB que institui as regiões não é citado nesses documentos,
-- por isso valid_from continua nulo.
update saude.municipality_health_region
set reference = case region_id
  when 'alto-acre' then 'PRI-AC, Análise da Situação de Saúde da Região do Alto Acre, p. 7 (AC-PRI, consulta 2026-12-03)'
  when 'baixo-acre-purus' then 'PRI-AC, Análise da Situação de Saúde da Região do Baixo Acre, p. 8 (AC-PRI, consulta 2026-12-03)'
  when 'jurua-tarauaca-envira' then 'PRI-AC, Análise da Situação de Saúde da Região do Juruá, p. 7 (AC-PRI, consulta 2026-12-03)'
end;
