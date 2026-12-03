-- Sementes: fontes, 22 municípios (BR-LOC, consulta 2026-12-03) e regiões de saúde (seção 5 de saude-do-acre.md).
insert into saude.source (id, name, url) values
  ('BR-CNES-API', 'CNES - API de dados abertos', 'https://apidadosabertos.saude.gov.br/cnes/estabelecimentos'),
  ('BR-LOC', 'IBGE - API de localidades', 'https://servicodados.ibge.gov.br/api/v1/localidades/estados/12/municipios'),
  ('BR-MALHAS', 'IBGE - malhas territoriais', 'https://geoftp.ibge.gov.br/organizacao_do_territorio/malhas_territoriais/')
on conflict (id) do nothing;

insert into saude.municipality (ibge_code, name, uf_code) values
  ('1200013', 'Acrelândia', '12'),
  ('1200054', 'Assis Brasil', '12'),
  ('1200104', 'Brasiléia', '12'),
  ('1200138', 'Bujari', '12'),
  ('1200179', 'Capixaba', '12'),
  ('1200203', 'Cruzeiro do Sul', '12'),
  ('1200252', 'Epitaciolândia', '12'),
  ('1200302', 'Feijó', '12'),
  ('1200328', 'Jordão', '12'),
  ('1200336', 'Mâncio Lima', '12'),
  ('1200344', 'Manoel Urbano', '12'),
  ('1200351', 'Marechal Thaumaturgo', '12'),
  ('1200385', 'Plácido de Castro', '12'),
  ('1200393', 'Porto Walter', '12'),
  ('1200401', 'Rio Branco', '12'),
  ('1200427', 'Rodrigues Alves', '12'),
  ('1200435', 'Santa Rosa do Purus', '12'),
  ('1200450', 'Senador Guiomard', '12'),
  ('1200500', 'Sena Madureira', '12'),
  ('1200609', 'Tarauacá', '12'),
  ('1200708', 'Xapuri', '12'),
  ('1200807', 'Porto Acre', '12')
on conflict (ibge_code) do nothing;

insert into saude.health_region (id, name) values
  ('baixo-acre-purus', 'Baixo Acre e Purus'),
  ('alto-acre', 'Alto Acre'),
  ('jurua-tarauaca-envira', 'Juruá e Tarauacá/Envira')
on conflict (id) do nothing;

-- valid_from fica nulo: o ato da CIB que define a vigência ainda não foi localizado.
insert into saude.municipality_health_region (ibge_code, region_id, reference) values
  ('1200013', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200138', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200179', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200328', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200344', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200385', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200807', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200401', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200435', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200500', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200450', 'baixo-acre-purus', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200054', 'alto-acre', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200104', 'alto-acre', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200252', 'alto-acre', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200708', 'alto-acre', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200203', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200302', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200336', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200351', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200393', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200427', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)'),
  ('1200609', 'jurua-tarauaca-envira', 'PES-AC p.98 / AC-PRI (saude-do-acre.md v1.1, secao 5)')
on conflict (ibge_code, reference) do nothing;
