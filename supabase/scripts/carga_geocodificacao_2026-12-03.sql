-- Resultados aceitos da geocodificação de 2026-12-03 (Nominatim/OpenStreetMap).
-- Origem e rejeições: dados/geocodificacao_cnes_2026-12-03.json. Só grava pontos dentro do município declarado.
with g (cnes, lat, lon, precisao, consulta, osm_ref, rotulo) as (values
  ('0196789', -8.1579168, -70.7615314, 'rua', '65 JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('0931977', -9.9657991, -67.8340778, 'numero', '2973 NACOES UNIDAS, Rio Branco, Acre', 'node/10704714389', '2973, Avenida Nações Unidas, Estação Experimental, Rio Branco, Acre, Região Norte, 69918-148, Brasil'),
  ('0955981', -9.9730968, -67.8126737, 'numero', '883 FLORIANO PEIXOTO, Rio Branco, Acre', 'node/10704693026', '883, Rua Floriano Peixoto, Papoco, Rio Branco, Acre, Região Norte, 69900-090, Brasil'),
  ('1059505', -9.9697459, -67.8093932, 'numero', '837 RUA MARECHAL DEODORO, Rio Branco, Acre', 'node/10704705585', '837, Rua Marechal Deodoro, Ipase, Rio Branco, Acre, Região Norte, 69900-333, Brasil'),
  ('2831465', -8.1579168, -70.7615314, 'rua', '129 RUA JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('2841096', -9.9622168, -67.8095286, 'numero', '45 RUA FRANCISCO MANGABEIRA, Rio Branco, Acre', 'node/10704722023', '45, Rua Francisco Mangabeira, Bosque, Rio Branco, Acre, Região Norte, 69900-694, Brasil'),
  ('2947110', -8.1657472, -70.7675066, 'rua', 'ANTONIO PINTO, Tarauacá, Acre', 'way/274176289', 'Rua Antônio Pinto, Bairro Senador Pompeu, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('3076407', -8.1582452, -70.7771284, 'rua', 'RUA EPAMINONDAS JACOME, Tarauacá, Acre', 'way/948390820', 'Rua Epaminondas Jacome, Copacabana, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('3567923', -9.9554235, -67.8146759, 'numero', '806 ALVORADA, Rio Branco, Acre', 'node/10704722609', '806, Rua Alvorada, Bosque, Rio Branco, Acre, Região Norte, 69900-631, Brasil'),
  ('4204611', -8.1582452, -70.7771284, 'rua', '1341 EPAMINONDAS JACOME, Tarauacá, Acre', 'way/948390820', 'Rua Epaminondas Jacome, Copacabana, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('4259882', -9.9658179, -67.8095761, 'numero', '1108 QUINTINO BOCAIUVA, Rio Branco, Acre', 'node/10704699987', '1108, Rua Quintino Bocaiúva, José Augusto, Rio Branco, Acre, Região Norte, 69900-809, Brasil'),
  ('4273419', -8.1579168, -70.7615314, 'rua', '65 JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('4313518', -8.1579168, -70.7615314, 'rua', '75 JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('4411129', -8.1504634, -70.7710004, 'rua', '960 TANCREDO NEVES, Tarauacá, Acre', 'way/274176257', 'Avenida Presidente Tancredo de Almeida Neves, Vila Seabra, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('4587499', -11.0275878, -68.7429284, 'rua', 'AVENIDA SANTOS DUMONT, Epitaciolândia, Acre', 'way/187181182', 'Avenida Santos Dumont, José Hassem, Epitaciolândia, Acre, Região Norte, 69934-000, Brasil'),
  ('4813391', -7.6295424, -72.6761254, 'rua', '306 ALFREDO TELES, Cruzeiro do Sul, Acre', 'way/242156495', 'Rua Alfredo Teles, Copacabana, Cruzeiro do Sul, Acre, Região Norte, 69980-000, Brasil'),
  ('4852761', -8.1582452, -70.7771284, 'rua', '1341 EPAMINONDAS JACOME, Tarauacá, Acre', 'way/948390820', 'Rua Epaminondas Jacome, Copacabana, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('4929888', -8.1582452, -70.7771284, 'rua', '1341 EPAMINONDAS JACOME, Tarauacá, Acre', 'way/948390820', 'Rua Epaminondas Jacome, Copacabana, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('5632013', -9.9660028, -67.8144948, 'rua', '870 HUGO CARNEIRO, Rio Branco, Acre', 'way/135213672', 'Rua Hugo Carneiro, Bosque, Rio Branco, Acre, Região Norte, 69909-720, Brasil'),
  ('5716519', -8.1579168, -70.7615314, 'rua', '129 RUA JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('7564511', -8.1582452, -70.7771284, 'rua', '300 EPAMINONDAS JACOME, Tarauacá, Acre', 'way/948390820', 'Rua Epaminondas Jacome, Copacabana, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('7780818', -8.1708908, -70.7830527, 'rua', '661 RUA JOAO PESSOA, Tarauacá, Acre', 'way/914752472', 'Rua João Pessoa, Bairro do Ipepaconha, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('8069573', -8.161911, -70.7627295, 'rua', '92 GENERALISSIMO DEODORO, Tarauacá, Acre', 'way/34777463', 'Rua Generalissimo Deodoro, Bairro Senador Pompeu, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('8114900', -9.9666944, -67.8177949, 'rua', 'NACOES UNIDAS, Rio Branco, Acre', 'way/135211634', 'Avenida Nações Unidas, Bosque, Rio Branco, Acre, Região Norte, 69900-478, Brasil'),
  ('8456682', -9.9858643, -67.8475506, 'numero', '2320 DA FLORESTA, Rio Branco, Acre', 'node/10704707662', '2320, Estrada da Floresta, Floresta Sul, Rio Branco, Acre, Região Norte, 69912-212, Brasil'),
  ('9189351', -8.1579168, -70.7615314, 'rua', '65 JUSTINIANO DE SERPA, Tarauacá, Acre', 'way/37952501', 'Rua Justiniano de Serpa, Bairro Triangulo, Tarauacá, Acre, Região Norte, 69970-970, Brasil'),
  ('9417702', -8.1594522, -70.7679341, 'rua', '119 ANTONIO FROTA, Tarauacá, Acre', 'way/274176231', 'Avenida Antônio Frota, Bairro Senador Pompeu, Tarauacá, Acre, Região Norte, 69970-970, Brasil')
)
insert into saude.facility_geocode (cnes, geom, precisao, servico, consulta, osm_ref, rotulo, geocoded_on)
select g.cnes, extensions.st_setsrid(extensions.st_makepoint(g.lon, g.lat), 4326), g.precisao,
       'Nominatim (OpenStreetMap)', g.consulta, g.osm_ref, g.rotulo, date '2026-12-03'
from g
join saude.facility_snapshot fs on fs.cnes = g.cnes and fs.coord_status = 'fora_do_municipio'
join saude.municipality m on m.ibge_code = fs.municipality_code
where extensions.st_covers(m.geom, extensions.st_setsrid(extensions.st_makepoint(g.lon, g.lat), 4326))
on conflict (cnes) do update set geom = excluded.geom, precisao = excluded.precisao, consulta = excluded.consulta,
  osm_ref = excluded.osm_ref, rotulo = excluded.rotulo, geocoded_on = excluded.geocoded_on;
