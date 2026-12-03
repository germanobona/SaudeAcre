-- Classificação dos estabelecimentos: dicionário de tipos de unidade (BR-CNES-API /cnes/tipounidades,
-- consulta 2026-12-03) e visão com os atributos usados no painel.
-- unit_group é um agrupamento próprio do projeto (decisão de projeto, não é classificação oficial).

create table saude.cnes_unit_type (
  code        text primary key,
  description text not null,
  unit_group  text not null,
  group_label text not null
);

insert into saude.cnes_unit_type (code, description, unit_group, group_label) values
  ('1', 'POSTO DE SAUDE', 'atencao_basica', 'Atenção básica'),
  ('2', 'CENTRO DE SAUDE/UNIDADE BASICA', 'atencao_basica', 'Atenção básica'),
  ('4', 'POLICLINICA', 'clinicas', 'Clínicas e policlínicas'),
  ('5', 'HOSPITAL GERAL', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('7', 'HOSPITAL ESPECIALIZADO', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('15', 'UNIDADE MISTA', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('20', 'PRONTO SOCORRO GERAL', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('21', 'PRONTO SOCORRO ESPECIALIZADO', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('22', 'CONSULTORIO ISOLADO', 'consultorios', 'Consultórios isolados'),
  ('32', 'UNIDADE MOVEL FLUVIAL', 'unidades_moveis', 'Unidades móveis'),
  ('36', 'CLINICA/CENTRO DE ESPECIALIDADE', 'clinicas', 'Clínicas e policlínicas'),
  ('39', 'UNIDADE DE APOIO DIAGNOSE E TERAPIA (SADT ISOLADO)', 'diagnostico', 'Diagnóstico e terapia'),
  ('40', 'UNIDADE MOVEL TERRESTRE', 'unidades_moveis', 'Unidades móveis'),
  ('42', 'UNIDADE MOVEL DE NIVEL PRE-HOSPITALAR NA AREA DE URGENCIA', 'unidades_moveis', 'Unidades móveis'),
  ('43', 'FARMACIA', 'farmacias', 'Farmácias'),
  ('50', 'UNIDADE DE VIGILANCIA EM SAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('60', 'COOPERATIVA OU EMPRESA DE CESSAO DE TRABALHADORES NA SAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('61', 'CENTRO DE PARTO NORMAL - ISOLADO', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('62', 'HOSPITAL/DIA - ISOLADO', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('64', 'CENTRAL DE REGULACAO DE SERVICOS DE SAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('67', 'LABORATORIO CENTRAL DE SAUDE PUBLICA LACEN', 'diagnostico', 'Diagnóstico e terapia'),
  ('68', 'CENTRAL DE GESTAO EM SAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('69', 'CENTRO DE ATENCAO HEMOTERAPIA E OU HEMATOLOGICA', 'diagnostico', 'Diagnóstico e terapia'),
  ('70', 'CENTRO DE ATENCAO PSICOSSOCIAL', 'psicossocial', 'Atenção psicossocial'),
  ('71', 'CENTRO DE APOIO A SAUDE DA FAMILIA', 'atencao_basica', 'Atenção básica'),
  ('72', 'UNIDADE DE ATENCAO A SAUDE INDIGENA', 'saude_indigena', 'Saúde indígena'),
  ('73', 'PRONTO ATENDIMENTO', 'hospitais_urgencia', 'Hospitais e urgência'),
  ('74', 'POLO ACADEMIA DA SAUDE', 'atencao_basica', 'Atenção básica'),
  ('75', 'TELESSAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('76', 'CENTRAL DE REGULACAO MEDICA DAS URGENCIAS', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('77', 'SERVICO DE ATENCAO DOMICILIAR ISOLADO(HOME CARE)', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('78', 'UNIDADE DE ATENCAO EM REGIME RESIDENCIAL', 'psicossocial', 'Atenção psicossocial'),
  ('79', 'OFICINA ORTOPEDICA', 'diagnostico', 'Diagnóstico e terapia'),
  ('80', 'LABORATORIO DE SAUDE PUBLICA', 'diagnostico', 'Diagnóstico e terapia'),
  ('81', 'CENTRAL DE REGULACAO DO ACESSO', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('82', 'CENTRAL DE NOTIFICACAO,CAPTACAO E DISTRIB DE ORGAOS ESTADUAL', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('83', 'POLO DE PREVENCAO DE DOENCAS E AGRAVOS E PROMOCAO DA SAUDE', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('84', 'CENTRAL DE ABASTECIMENTO', 'gestao_outros', 'Gestão, vigilância e outros'),
  ('85', 'CENTRO DE IMUNIZACAO', 'gestao_outros', 'Gestão, vigilância e outros');

-- Retrato mais recente, um registro por estabelecimento, já com ponto escolhido e classificação.
create view saude.facility_current with (security_invoker = true) as
select fs.cnes, fs.snapshot_date, fs.municipality_code, fs.nome_fantasia, fs.razao_social,
       fs.tipo_unidade_codigo, t.description as tipo_unidade, t.unit_group, t.group_label,
       fs.natureza_juridica,
       case left(fs.natureza_juridica, 1)   -- grupos da tabela de natureza jurídica (CONCLA/IBGE)
         when '1' then 'administracao_publica'
         when '2' then 'entidade_empresarial'
         when '3' then 'sem_fins_lucrativos'
         when '4' then 'pessoa_fisica'
       end as natureza_grupo,
       fs.esfera_administrativa,
       fs.atende_sus_ambulatorial = 'SIM' as atende_sus_ambulatorial,
       fs.motivo_desabilitacao,
       fs.motivo_desabilitacao is not null as tem_motivo_desabilitacao,
       p.geom, p.point_source, p.geocode_precisao, fs.coord_status, fs.coord_issue
from saude.facility_snapshot fs
join saude.facility_point p on p.cnes = fs.cnes and p.snapshot_date = fs.snapshot_date
left join saude.cnes_unit_type t on t.code = fs.tipo_unidade_codigo;

revoke all on saude.cnes_unit_type, saude.facility_current from anon, authenticated;
