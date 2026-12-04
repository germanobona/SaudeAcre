---
titulo: "Saúde no Acre — fontes, indicadores e plano de dados"
versao: "1.6"
idioma: "pt-BR"
data_consulta: "2026-12-03"
uf_ibge: "12"
escopo: "Rede, produção, vigilância, regulação, finanças, território, saúde indígena e suplementar"
---

# Saúde no Acre — fontes, indicadores e plano de dados

Use este documento para descobrir fontes, reproduzir consultas e implantar um catálogo de dados da saúde do Acre. Os números publicados abaixo têm recortes explícitos. As frequências de coleta e a arquitetura são propostas para implementação.

## 1. Evidência e instruções para agentes

| Estado | Significado |
|---|---|
| `publicacao_conferida` | A página oficial consultada em 2026-12-03 exibia o valor ou metadado descrito. |
| `fonte_conferida` | O portal, catálogo ou documento foi localizado e consultado. A extração integral, a resposta da API e os totais da base permanecem sujeitos a testes próprios. |
| `reportado_anteriormente` | Informação presente no trecho recuperado da pesquisa anterior. Ver a ressalva e o estado de conferência atual. |
| `a_conferir` | Endereço, recurso, competência ou alegação com conferência pendente nesta edição. |
| `proposta` | Decisão de modelagem, integração ou operação sugerida neste documento. |

A pesquisa anterior foi datada de 2026-12-03 e está em <chatgpt-conversation://6b118c62-73b4-83e9-ae76-f093c8fd1645>. O histórico retornou os primeiros 20 mil caracteres da resposta principal, até a seção de bases cartográficas. O restante foi recomposto a partir do escopo solicitado e das fontes oficiais localizadas. A seção 9 é uma minuta nova. Nenhuma base foi integralmente importada ou reconciliada com registros de origem nesta edição.

Para responder ou alimentar um painel:

1. Identifique `source_id`, URL, território, unidade de medida, período de referência, data de publicação quando disponível e data da extração.
2. Preserve o valor e o rótulo exibidos. Use campos distintos para ocorrência, competência, versão e data de captura. Em indicadores de fila, preserve o horário literal publicado e deixe o fuso como desconhecido se a fonte não o declarar.
3. Registre filtros, método e estado de evidência. Atribua `null` ao que está ausente e mantenha zero observado, ausência, supressão e dado não aplicável como situações distintas.
4. Em divergências, guarde as duas observações com origem, competência e motivo em investigação. Libere uma versão consolidada após revisão.
5. Cite o registro publicado com a data. Se a pergunta exige o valor mais recente, consulte novamente a fonte e guarde o resultado da nova consulta.

## 2. Catálogo estadual

| ID | Fonte e URL | Uso e fronteiras | Evidência |
|---|---|---|---|
| AC-OBS | Observatório em Saúde <https://observatorio.saude.ac.gov.br/> | Navegação para serviços, boletins, planejamento e transparência. | reportado_anteriormente |
| AC-UNID | Acompanhamento <https://observatorio.saude.ac.gov.br/acompanhamento/> | Monitoramento de unidades. Inventariar unidades cobertas, período, definição dos atendimentos, ocupação, espera, origem e disponibilidade de exportação antes de integrar. | fonte_conferida para a página |
| AC-FILA | Indicadores <https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/> | Fila ambulatorial agregada. A página oferece seções de risco, procedimentos, municípios, regionais e demografia. Cobertura e regras de movimentação precisam de dicionário. | publicacao_conferida para a seção 6 |
| AC-FILA-CID | Consulta do cidadão <https://observatorio.saude.ac.gov.br/fila-regulacao/> | Consulta individual por CPF ou CNS e panorama público. Para o projeto, usar apenas o painel agregado. | fonte_conferida |
| AC-BOL | Boletins <https://observatorio.saude.ac.gov.br/boletins/> | Vigilância local. Extrair período, tabela/página, data de corte e edição. | fonte_conferida para o índice |
| AC-CIEGES | CIEGES <https://cieges.saude.ac.gov.br/> | Integração e análise para gestão, indicadores, ferramentas e escalas. Confirmar acesso público, API, exportação, escopo, manutenção e responsável. | fonte_conferida para a página |
| AC-SERV | Serviços SESACRE <https://servicos.saude.ac.gov.br/> | Diretório de sistemas e serviços estaduais. | reportado_anteriormente |
| AC-SES | SESACRE <https://saude.ac.gov.br/> e transparência <https://saude.ac.gov.br/transparencia/> | Informações institucionais, políticas, documentos e ações. | reportado_anteriormente |
| AC-TRANS | Transparência do Acre <https://transparencia.ac.gov.br/> e seção Saúde <https://transparencia.ac.gov.br/conteudo/saude-2> | Despesas, contratos, execução e prestação de contas. | reportado_anteriormente |
| AC-GEST | Instrumentos de gestão <https://observatorio.saude.ac.gov.br/transparencia/instrumentos-de-gestao/> | Índice de planos, programações e relatórios. Conferir completude por exercício. | fonte_conferida |
| AC-PRI | Planejamento Regional Integrado <https://observatorio.saude.ac.gov.br/transparencia/planejamento-regional-integrado/> | Análises da situação de saúde, prioridades, objetivos, metas e indicadores regionais. | fonte_conferida |
| AC-OBS-TRANS | Transparência do Observatório <https://observatorio.saude.ac.gov.br/transparencia/> | Acesso a instrumentos, PRI e documentos do Conselho Estadual de Saúde (CES). | reportado_anteriormente |

O relato anterior citava cobertura vacinal com dados até 2026-09-30 e relatórios VIGIAGUA dos dois primeiros quadrimestres de 2026. Estas referências são `reportado_anteriormente`; os PDFs, datas de corte e tabelas específicas ficam `a_conferir`. A atualização contínua anunciada para serviços estaduais precisa ser verificada por painel e unidade.

## 3. Rede assistencial e localização

### CNES como cadastro de referência

- **BR-CNES** — catálogo oficial consultado <https://dadosabertos.saude.gov.br/dataset/cnes-cadastro-nacional-de-estabelecimentos-de-saude>.
- **BR-CNES-HIST** — catálogo histórico indicado na pesquisa anterior <https://dadosabertos.saude.gov.br/dataset/cnes_estabelecimentos_cadastrados>.
- **BR-CNES-CONSULTA** — consulta individual indicada anteriormente <https://estabelecimentos.saude.gov.br/>.
- **BR-CNES-API** — endpoint indicado anteriormente <https://apidadosabertos.saude.gov.br/cnes/estabelecimentos>. Testar parâmetros reais, filtro territorial, paginação, volumes e respostas sem resultados antes de automatizar. O catálogo confirma oferta de API.
- **BR-CNES-LEITOS** — catálogo complementar <https://dadosabertos.saude.gov.br/dataset/cnes_leitos_cadastrados>. O catálogo foi localizado com recurso de 2026. Selecionar competência e separar leitos totais, SUS, tipo, situação e universo classificado.
- **SIGTAP** — tabela de procedimentos, medicamentos e OPM do SUS <http://sigtap.datasus.gov.br/tabela-unificada/app/sec/inicio.jsp>. Usar versão compatível com a competência para classificar procedimentos.

Downloads nacionais referenciados na pesquisa anterior. Endereços preservados para teste e captura de hash.

| Recurso | URL explícita |
|---|---|
| Cadastro JSON | <https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/CNES/cnes_estabelecimentos_json.zip> |
| Estabelecimentos 2026 CSV | <https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/saes/drac/CNES_Estabelecimento/csv/cnes_estabelecimentos_cadastrados_2026_csv.zip> |
| Estabelecimentos 2025 CSV | <https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/saes/drac/CNES_Estabelecimento/csv/cnes_estabelecimentos_cadastrados_2025_csv.zip> |
| Estabelecimentos 2024 CSV | <https://s3.sa-east-1.amazonaws.com/ckan.saude.gov.br/saes/drac/CNES_Estabelecimento/csv/cnes_estabelecimentos_cadastrados_2024_csv.zip> |

**Metadado de atualização.** A pesquisa anterior registrou 2026-12-02 para o JSON. Na consulta de 2026-12-03, o catálogo canônico exibia 2026-12-03 nas quatro entradas, incluindo a API. Uma [versão indexada do catálogo](https://dadosabertos.saude.gov.br/dataset/cnes-cadastro-nacional-de-estabelecimentos-de-saude?trk=article-ssr-frontend-pulse_little-text-block) ainda mostrava 2026-12-02. Essas datas descrevem o catálogo. A competência, o conteúdo e o momento de atualização de cada estabelecimento precisam ser verificados nos arquivos ou sistemas competentes.

**Campos e relações.** Preservar CNES como texto de sete dígitos, município como código IBGE de sete dígitos, nome fantasia e razão social, endereço, bairro, CEP, latitude/longitude, tipo, gestão, natureza jurídica, situação cadastral e indicadores de atendimento SUS. Relacionar leitos, equipamentos, instalações, serviços, habilitações, equipes e vínculos de profissionais por CNES e competência, respeitando a granularidade do arquivo. Vínculos representam alocações e podem se repetir por profissional.

**Mapa.** Selecionar estabelecimentos da UF 12, cruzar códigos municipais com o IBGE e testar coordenadas na malha da edição escolhida. Sinalizar ausência, zero, troca de eixos e pontos fora do município. Preservar valores originais e marcar a origem do ponto como cadastro, geocodificação de endereço ou confirmação local. Exibir estabelecimentos sem ponto em uma lista separada do mapa e mostrar o percentual georreferenciado. Validar funcionamento, horário, endereço e acesso com gestores locais quando o uso for orientar deslocamentos. CNES é um cadastro administrativo.

## 4. Produção assistencial do SUS

| ID | Sistema e URL | Medidas, dimensão e cuidados |
|---|---|---|
| BR-SIA | SIA/SUS <https://dadosabertos.saude.gov.br/dataset/sia_producao_ambulatorial> | Consultas, exames, fisioterapia, hemodiálise, quimioterapia e demais procedimentos conforme SIGTAP. Somar quantidade aprovada no recorte definido. Campos de quantidade apresentada e valor aprovado ficam em medidas distintas. Tabular por CNES executante, competência e procedimento. Catálogo conferido. |
| BR-SIH | SIH/SUS <https://dadosabertos.saude.gov.br/dataset/sih_producao_hospitalar> | Internações financiadas pelo SUS, AIH, procedimentos hospitalares, diagnóstico, permanência, óbito hospitalar e valores quando presentes. Definir internação e tratamento de AIH de continuidade antes da contagem. Produzir visões de residência e local de internação separadas. Catálogo conferido. |
| BR-SIAPS | Siaps <https://sisaps.saude.gov.br/sistemas/siaps/> e [manual do módulo assistencial](https://sisaps.saude.gov.br/sistemas/siaps/docs/manual/vigilancia-praticas-assistenciais/) | APS, atendimentos individuais e odontológicos, visitas, procedimentos e atividades coletivas conforme relatório. Usar recorte de equipe, município, prática, grupo populacional ou competência quando ofertado. Guardar as métricas distintas de pessoas atendidas e atendimentos. Fonte e manual conferidos. |
| BR-SISAB | SISAB <https://sisab.saude.gov.br/> | Referência para séries históricas da APS. Registrar a transição para o Siaps e testar janela de sobreposição, definição, filtros e validação antes de juntar as séries. Portal conferido. |
| BR-SUS360 | SUS 360º <https://sus360.saude.gov.br/> | Painéis de rede, produção consolidada, cirurgias, oncologia, hemodiálise, ofertas integradas e capacidade instalada, segundo o relato anterior. Confirmar cada módulo e seu estado. |
| BR-TABNET | DATASUS TabNet <https://datasus.saude.gov.br/informacoes-de-saude-tabnet/> | Comparação de totais e consultas por recorte. Documentar tabela, linha, coluna, filtros e data. |

O Ministério divulgou em 2026-07-17 novos recortes territoriais e populacionais nos relatórios públicos do Siaps, como raça/cor, escolaridade e vínculo com povos ou comunidades tradicionais. A notícia foi conferida. <https://www.gov.br/saude/pt-br/assuntos/noticias/2026/julho/siaps-atualizacao-do-sistema-de-informacoes-da-atencao-primaria-amplia-busca-por-perfil-territorial-de-saude/>

Para responder “quantos atendimentos houve?”, primeiro escolha a medida para a pergunta. Atendimentos registrados na APS, procedimentos ambulatoriais aprovados, internações e pessoas distintas são séries diferentes. Somá-las gera dupla contagem. Para residentes do Acre atendidos fora da UF, a extração exclusiva dos estabelecimentos acreanos é insuficiente. Separe também produção SUS de produção dos sistemas estaduais e de saúde suplementar.

## 5. Epidemiologia, finanças, território e outras redes

### Vigilância e indicadores populacionais

| ID | Fonte | Aplicação e regra |
|---|---|---|
| BR-SIM | SIM via <https://datasus.saude.gov.br/informacoes-de-saude-tabnet/> | Óbitos por residência ou ocorrência, causa básica CID-10 e idade. Mortalidade infantil por mil nascidos vivos. Razão de mortalidade materna por 100 mil nascidos vivos. |
| BR-SINASC | SINASC <https://dadosabertos.saude.gov.br/dataset/sistema-de-informacao-sobre-nascidos-vivos-sinasc> | Nascidos vivos, prematuridade, tipo de parto e pré-natal. Denominador com residência e período compatíveis. |
| BR-SINAN | SINAN <https://portalsinan.saude.gov.br/> e <https://dadosabertos.saude.gov.br/> | Dengue, chikungunya, tuberculose, hanseníase, hepatites e demais agravos conforme regras próprias. Diferenciar notificação, confirmação, incidência e data de início dos sintomas. |
| BR-SRAG | SIVEP-Gripe <https://dadosabertos.saude.gov.br/> | Síndrome respiratória aguda grave. Fixar data ou semana epidemiológica, classificação e data de extração. Revisões retroativas são possíveis. |
| BR-MALARIA | SIVEP-Malária <https://dadosabertos.saude.gov.br/> | Selecionar o recurso pertinente e preservar município de notificação, residência e provável infecção quando disponíveis. Documentar numerador, população sob risco e metodologia do indicador. |
| BR-IMUN | SI-PNI e painéis oficiais via <https://datasus.saude.gov.br/informacoes-de-saude-tabnet/> e <https://dadosabertos.saude.gov.br/> | Doses e cobertura por imunizante, esquema, faixa etária, período e território. Conferir denominador e duplicidades. Coberturas acima de 100% exigem leitura metodológica. |
| AC-AGUA | VIGIAGUA e boletins <https://observatorio.saude.ac.gov.br/boletins/> | Qualidade da água. Vincular parâmetro, universo amostrado, período e município. O boletim pode representar apenas parte dos sistemas de abastecimento. |

Endereços de vigilância acima são referências para extração. O índice estadual foi conferido. Seleção de recursos, versões e números por agravo permanece pendente. Para doenças crônicas, combinar APS, SIM e SIH conforme a pergunta. Para saúde mental, cruzar rede CAPS no CNES com produção SIA/SIH. Para queimadas e enchentes, alinhar exposição, tempo e território antes de avaliar associação com agravos respiratórios e qualidade da água.

### Finanças e prestação de contas

| ID | Fonte e URL | Uso |
|---|---|---|
| BR-FNS | Fundo Nacional de Saúde <https://portalfns.saude.gov.br/consultas/> | Repasses, pagamentos e saldos. Registrar fundo beneficiário, bloco, ação, competência e data do pagamento. |
| BR-SIOPS | SIOPS <https://portalfns.saude.gov.br/siops/> e <https://portalfns.saude.gov.br/siops/siops-downloads/> | Receitas e despesas em saúde por ente. Confirmar disponibilidade do webservice, exercício, período e situação da declaração. |
| AC-TRANS | Transparência <https://transparencia.ac.gov.br/> | Execução estadual por órgão, função, fonte, favorecido e estágio. |
| BR-TRANSF | Transferegov <https://www.gov.br/transferegov/> | Convênios, propostas, instrumentos e transferências. |
| BR-PNCP | PNCP <https://pncp.gov.br/> | Editais, contratações e instrumentos. Valores contratados e despesas pagas exigem rastreamento separado. |
| BR-DIGISUS | DigiSUS Gestor <https://digisusgmp.saude.gov.br/v1.5/transparencia/estados/AC> | Plano, pactuação, PAS, RDQA, RAG e situação da tramitação. Painel e indicação de download em CSV conferidos. |

Repasses e execução podem representar fases do mesmo recurso. Evite somá-los para estimar “investimento”. Distinga empenhado, liquidado e pago, orçamento autorizado e execução, recursos próprios e transferidos. Para gasto por habitante, declare o estágio, o ente, o exercício e o denominador. Para evolução em termos reais, registre deflator e ano-base. FNS, SIOPS, PNCP e Transferegov são rotas de consulta preservadas com integração pendente.

### Território e regionalização

O Plano Estadual anterior e o índice atual do PRI sustentam os três agrupamentos abaixo. O DigiSUS exibe uma macrorregião (“MACRO UNICA - AC”). Versionar os vínculos de região a município conforme a resolução CIB ou documento oficial aplicável à competência.

| Região de saúde | Municípios | Total |
|---|---|---:|
| Baixo Acre e Purus | Acrelândia, Bujari, Capixaba, Jordão, Manoel Urbano, Plácido de Castro, Porto Acre, Rio Branco, Santa Rosa do Purus, Sena Madureira, Senador Guiomard | 11 |
| Alto Acre | Assis Brasil, Brasiléia, Epitaciolândia, Xapuri | 4 |
| Juruá e Tarauacá/Envira | Cruzeiro do Sul, Feijó, Mâncio Lima, Marechal Thaumaturgo, Porto Walter, Rodrigues Alves, Tarauacá | 7 |

Fontes da lista e divisão <https://seplan.ac.gov.br/wp-content/uploads/2023/02/2.-PLANO-ESTADUAL-DE-SAUDE.pdf#page=98> e <https://observatorio.saude.ac.gov.br/transparencia/planejamento-regional-integrado/>.

- **BR-IBGE** — código da UF 12, Censo e estimativas <https://www.ibge.gov.br/cidades-e-estados/ac/.html>. Para denominadores oficiais, consulte a divulgação e as revisões <https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html?=&t=downloads>.
- **BR-MALHAS** — limites e versão da geometria <https://geoftp.ibge.gov.br/organizacao_do_territorio/malhas_territoriais/>.
- **BR-LOC** — códigos e lista municipal <https://servicodados.ibge.gov.br/api/v1/localidades/estados/12/municipios>.
- **BR-SIDRA** — séries e metadados <https://sidra.ibge.gov.br/>.
- Para cálculo de acesso, distinguir distância em linha reta e deslocamento real. Considerar viagens fluviais, rodoviárias e aéreas onde houver fonte e metodologia.

### Saúde indígena

- **BR-SESAI** — Secretaria de Saúde Indígena <https://www.gov.br/saude/pt-br/composicao/sesai>.
- **BR-PDSI** — índice oficial dos Planos Distritais 2024–2027, com Alto Rio Juruá e Alto Rio Purus, conferido em 2026-12-03. <https://www.gov.br/saude/pt-br/composicao/sesai/planos-distritais-2024-2027/>
- **BR-PDSI-JURUA** — Plano Alto Rio Juruá <https://www.gov.br/saude/pt-br/composicao/sesai/planos-distritais-2024-2027/plano-distrital-alto-rio-jurua>.
- **BR-PDSI-PURUS** — Plano Alto Rio Purus <https://www.gov.br/saude/pt-br/composicao/sesai/planos-distritais-2024-2027/plano-distrital-alto-rio-purus>.

Os DSEI têm recortes próprios que podem cruzar limites estaduais e municipais. Mapear DSEI, polo-base, UBSI, CASAI, equipes, municípios de interface, referências assistenciais e rotas apenas no nível autorizado para divulgação. Avaliar com SESAI/DSEI a existência de séries agregadas do SIASI, seus denominadores e a referência temporal. A disponibilidade de API pública do SIASI fica a conferir. Use população cadastrada pela SESAI para indicadores distritais quando essa for a metodologia e população indígena do Censo para perguntas demográficas com seu recorte próprio. Evite publicar geometrias sensíveis e células pequenas que permitam identificar comunidades ou pessoas.

### Saúde suplementar

- **BR-ANS** — Sala de Situação, TabNet, beneficiários por município, cobertura, operadoras e D-TISS <https://www.gov.br/ans/pt-br/acesso-a-informacao/perfil-do-setor/dados-e-indicadores-do-setor/dados-e-indicadores-do-setor/>.
- **BR-ANS-ABERTO** — catálogo <https://www.gov.br/ans/pt-br/acesso-a-informacao/perfil-do-setor/dados-abertos-1>.
- **BR-ANS-SIB-AC** — índice consultado com `sib_ativo_AC.zip`, marcado em 2026-11-05. O arquivo e suas competências internas ainda precisam ser conferidos. <https://dadosabertos.ans.gov.br/FTP/PDA/dados_de_beneficiarios_por_operadora/?C=M%3BO%3DA>
- **BR-ANS-SIB** — descrição oficial do cadastro <https://www.gov.br/ans/pt-br/sobre-o-sib>.

Tabular por competência, município informado, cobertura assistencial e operadora quando pertinente. Contabilizar vínculos de beneficiários, distinguindo médico-hospitalar e exclusivamente odontológico. Para taxa de cobertura, adotar o denominador e o recorte do indicador oficial ou declarar a fórmula própria. Um mesmo indivíduo pode ter vários vínculos e usar o SUS. A estimativa de cobertura em saúde suplementar não mede população exclusivamente atendida pelo SUS. Nenhum total acreano de beneficiários foi extraído nesta edição.

## 6. Indicadores e datas

Os valores desta tabela apareceram na pesquisa anterior e foram reencontrados em publicações oficiais. A conferência refere-se à publicação, com o escopo indicado em cada linha.

| ID | Valor | Campo temporal | Fonte | Ressalva |
|---|---:|---|---|---|
| POP-AC-2026 | 887.794 pessoas | Referência em 2026-07-01 | [IBGE Acre](https://www.ibge.gov.br/cidades-e-estados/ac/.html) e [nota da edição 2026](https://www.ibge.gov.br/estatisticas/sociais/populacao/9103-estimativas-de-populacao.html?=&t=downloads) | Estimativa. A ficha exibe uma nota genérica antiga, por isso a data de referência vem da divulgação de 2026. |
| MUN-AC | 22 municípios | Divisão descrita em fonte estadual | [IMC Acre](https://imc.ac.gov.br/wp-content/uploads/2024/07/Nota_Tecnica_Desmatamento_Acre_2018-2022.pdf#page=39) e agrupamentos da seção 5 | Número de municípios do estado. |
| LEITOS-AC-MS | Mais de 1.700 leitos ativos | Notícia de 2026-03-10, atualizada em 2026-10-27 | [Ministério da Saúde](https://www.gov.br/saude/pt-br/assuntos/noticias-para-os-estados/acre/2026/marco/acre-ultrapassa-1-7-mil-leitos-em-funcionamento-e-acompanha-maior-crescimento-sustentado-do-sus-na-decada) | Divulgação sobre a rede pública. Limiar publicado, sem extração por competência do CNES. |
| FILA-TOTAL | 320.805 registros | Painel 2026-12-01 03:00 | [AC-FILA](https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/) | Estoque de solicitações abrangidas pelo painel. |
| FILA-MEDIA | 462 dias | Painel 2026-12-01 03:00 | [AC-FILA](https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/) | Média exibida. Janela e regras de cálculo pendentes de dicionário. |
| FILA-MEDIANA | 299 dias | Painel 2026-12-01 03:00 | [AC-FILA](https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/) | Mediana exibida. |
| FILA-MAX | 3.535 dias | Painel 2026-12-01 03:00 | [AC-FILA](https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/) | Máximo exibido. |
| FILA-MOV | 26.545 entradas, 49.105 saídas, saldo −22.560 | Rótulo “Último mês” no painel de 2026-12-01 03:00 | [AC-FILA](https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/) | Janela exata a confirmar. Baixas incluem potencialmente cancelamentos e outros motivos. |

Movimentação por risco no mesmo painel e período. Os totais por linha de movimento conferem com os apresentados no painel.

| Risco | Entradas | Saídas |
|---|---:|---:|
| Eletivo | 18.049 | 43.068 |
| Urgência | 6.009 | 3.423 |
| Emergência | 1.686 | 2.388 |
| Prioridade | 801 | 226 |
| Total | 26.545 | 49.105 |

Uma pessoa pode ter múltiplas solicitações. O total de saídas não permite calcular procedimentos realizados. A consulta do cidadão também exibia “710 Municípios”, sem metodologia para esse campo. Preserve-o como anomalia da fonte até confirmação do significado, sem usar como contagem de municípios acreanos. <https://observatorio.saude.ac.gov.br/fila-regulacao/>

## 7. Matriz de atualização e documentos estratégicos

As cadências são **propostas de verificação**, com publicação condicionada a versões realmente disponíveis.

| Grupo | Verificar | Unidade temporal | Revisar e testar |
|---|---|---|---|
| CNES cadastro | Semanal | Data do snapshot e competência quando publicada | Hash, duplicatas de CNES, pontos e distribuição por município. |
| CNES capacidade | Mensal | Competência | Leitos SUS/totais, tipos, status, equipamentos, equipes e vínculos. Reprocessar competências alteradas. |
| Observatório e fila | Diária, conforme formato e condições de acesso | Data/hora do painel | Atualizar se houver snapshot novo. Conferir somas, alterações de cobertura e anomalias. |
| SIA e SIH | Mensal | Competência do arquivo, processamento e ocorrência se disponíveis | Reconsultar últimos seis meses como ponto de partida. Comparar recortes com TabNet e registrar revisões. |
| Siaps e SISAB | Mensal | Competência e relatório | Comparar definições e versões. Registrar supressões e recortes que deixaram de ser disponíveis. |
| SINAN, SRAG, malária e boletins | Semanal em monitoramento e mensal no consolidado | Semana, mês, ano ou edição | Reprocessar as janelas afetadas por atraso e reclassificação. Identificar dados preliminares. |
| SIM, SINASC e imunização | Mensal para detectar novas safras | Ano de referência, competência ou janela oficial | Registrar versão preliminar/final e revisar denominadores. |
| FNS, SIOPS e transparência | Mensal e em fechamento fiscal | Data de pagamento, período declarado e exercício | Conferir estágio, fonte, município ou fundo. Detectar retificações. |
| IBGE, regiões e malhas | Anual e por nova resolução ou revisão | Data de referência, edição e vigência | Testar os 22 vínculos municipais e versionar a geografia. |
| SESAI/DSEI | Trimestral para monitoramento de divulgação | Ano, período local e versão do plano | Revalidar recorte do território, definição e permissão de divulgação. |
| ANS/SIB | Mensal para verificar arquivo. Alternativa trimestral no TabNet | Competência observada no arquivo | Conferir vínculo, cobertura, município e revisões. |
| Planejamento e contratos | Mensal e por ciclo do instrumento | Vigência, publicação, exercício e situação | Conferir versão, ato de aprovação, PDF e identificadores. |

### Inventário estratégico

| Documento | Função e como localizar |
|---|---|
| Plano Estadual de Saúde 2024–2027 | Diretrizes, objetivos, metas e indicadores estaduais. PDF oficial localizado. <https://saude.ac.gov.br/wp-content/uploads/2025/03/PLANO_ESTADUAL_DE_SAUDE_2024_2027.pdf> |
| PAS, Programação Anual de Saúde | Metas e ações do exercício. Buscar PAS 2026 e históricos em AC-GEST e BR-DIGISUS, verificando situação e esfera. |
| RDQA, Relatório Detalhado do Quadrimestre Anterior | Execução quadrimestral. Localizar os três relatórios por ano e preservar o quadrimestre. Confirmar quais de 2026 estão publicados. |
| RAG, Relatório Anual de Gestão | Resultados e execução anual. Buscar RAG 2025, históricos e RAG 2026 quando publicado, com situação no conselho. |
| PRI, resoluções CIB e deliberações CES | Prioridades regionais, fluxos pactuados, metas e atos de aprovação. Usar AC-PRI e AC-OBS-TRANS. |
| Planos municipais de saúde | Conferir vigência municipal 2026–2029 e atos correspondentes em BR-DIGISUS. |
| Planos Distritais de Saúde Indígena 2024–2027 | Rede, prioridades e metas distritais. Usar BR-PDSI e conferir versões e atualizações. |
| PPA, LDO e LOA | Referência orçamentária e vínculo entre programa, ação e meta. Consultar atos do exercício via transparência estadual. |

Para cada documento, registrar título, ente, tipo, vigência, data, versão, órgão aprovador, ato, URL, hash, página e trecho de evidência. Para cada meta, registrar indicador, fórmula, linha de base, meta anual, resultado, escopo e versão documental. Validar manualmente linhas de tabela extraídas de PDF, sobretudo quando houver células mescladas ou OCR.

## 8. Arquitetura proposta

`Fonte oficial → n8n → arquivo bruto e manifesto → validação temporária → Supabase/PostgreSQL + PostGIS → consultas agregadas → interface desenvolvida com Claude Code e publicada na Vercel`

| Componente | Responsabilidade |
|---|---|
| n8n | Agendar e executar a aquisição por fonte, com timeout, repetição limitada, alertas e registro de execução. Usar API documentada, exportação oficial ou entrada manual com evidência conforme a fonte. Para arquivos volumosos, orquestrar um processo de transformação dedicado. |
| Supabase Storage | Guardar objetos permitidos e manifestos com fonte, versão, hash SHA-256, tamanho e horário. Separar armazenamento privado e arquivos liberados. |
| Supabase PostgreSQL | Manter dimensões, fatos, catálogo de fontes e versionamento. Publicar agregados com permissões explícitas. Ativar RLS nas tabelas expostas e testar os papéis. |
| PostGIS | Pontos de unidades, malhas e filtros territoriais. Guardar pontos em SRID 4326, indexar geometrias com GiST e escolher projeção adequada a distância e área quando necessário. |
| Interface (código próprio, desenvolvido com Claude Code) | Construir interface de busca, mapa, séries, filas agregadas, páginas municipais e fichas de metodologia. Exibir cobertura, competência, fonte, versão e data de captura. |
| Vercel | Hospedar a interface e rotas leves quando necessárias. Usar ambiente de testes antes da publicação. Manter credenciais privilegiadas no servidor e medir o tempo de resposta dos painéis. |
| Camada para agentes | Disponibilizar catálogo e dicionário em JSON/Markdown, e consultas agregadas com filtros, paginação, versão e citação. Usar busca textual para documentos com retorno de URL e página. |

Referências técnicas para implantação <https://supabase.com/docs/guides/database/extensions/postgis>, <https://docs.n8n.io/> e <https://vercel.com/docs>. A arquitetura foi desenhada para esta consolidação e permanece uma proposta.

### Modelo mínimo

| Entidade | Chave ou granularidade | Campos centrais |
|---|---|---|
| `source`, `source_release`, `ingest_run` | Fonte, edição/objeto e execução | URL, licença ou condições, cobertura, competência, hash, versão de parser, estado, timestamps, contagens e erro. |
| `municipality`, `municipality_health_region` | Município IBGE e vínculo com vigência | Nome, UF, versão da geometria, região, macro e ato de referência. |
| `facility`, `facility_snapshot` | CNES e CNES por competência/edição | Status, tipo, gestão, atendimento SUS, endereço, ponto, origem e qualidade. |
| `capacity_fact` | CNES, competência, categoria e universo | Quantidade, categorias de leitos/equipamentos/equipes, origem. |
| `production_fact` | Sistema, competência, território, CNES quando publicado, procedimento/prática e medida | Quantidade, valor, base temporal e local de residência ou execução. |
| `indicator_observation` | Indicador, recorte territorial, período, versão e fonte | Valor, unidade, numerador, denominador, estado de publicação, método e observações. Abrange vigilância, fila, APS e ANS. |
| `finance_fact` | Ente/fundo, período, origem, estágio, programa e identificador da transação ou agregado | Valor nominal, moeda, classificação, favorecido quando cabível e origem. |
| `document`, `document_indicator` | Documento por versão e indicador por página/ano | Vigência, aprovação, URL, hash, meta, resultado e evidência. |

Preservar o universo e a granularidade originais. Um agregado municipal sem CNES permanece municipal. Normalizar códigos conforme dicionário da fonte antes de relacionar registros, com tabela de correspondência para códigos reduzidos. Guardar datas em ISO 8601 e quantidades monetárias em tipo decimal com moeda BRL.

Exemplo de observação para intercâmbio com agentes:

```json
{
  "indicator_id": "FILA-TOTAL",
  "source_id": "AC-FILA",
  "source_url": "https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/",
  "territory_type": "uf",
  "territory_id": "12",
  "value": 320805,
  "unit": "registros_na_fila",
  "as_of_local": "2026-12-01T03:00:00",
  "source_timezone": null,
  "checked_on": "2026-12-03",
  "evidence_status": "publicacao_conferida",
  "note": "Estoque exibido para o universo do painel ambulatorial estadual."
}
```

### Publicação, acesso e reprocessamento

1. Identificar cada entrada por fonte, objeto, competência e hash. Reprocessar quando mudar o objeto ou a versão do parser. Manter uma restrição de unicidade para impedir duplicação em reenvios concorrentes.
2. Carregar a edição em área temporária, validar estrutura, chaves, volume e totais de controle. Em caso de erro, manter publicada a edição válida anterior e guardar a rejeitada para revisão.
3. Promover a edição inteira em transação e marcar se substitui uma edição anterior. Manter histórico de revisões e trilha de auditoria. Registrar presenças parciais por mês, unidade e município.
4. Expor somente os agregados necessários. Aplicar controle de acesso e regras de supressão aprovadas para recortes sensíveis. Manter chaves administrativas fora do cliente e limitar a leitura dos objetos brutos.
5. Acompanhar atraso de publicação, divergência de totais, campos perdidos e mudanças de método. Classificar atraso da fonte e falha de coleta separadamente.

## 9. Minuta de solicitação à SESACRE

**Canal oficial consultado** — Pedido de Acesso à Informação no Fala.BR <https://falabr.cgu.gov.br/>, conforme orientação da CGE do Acre <https://cge.ac.gov.br/acesso-a-informacao-2/> e do [Portal da Transparência do Acre](https://www.transparencia.ac.gov.br/conteudo/perguntas-frequentes). Destino pretendido: Secretaria de Estado de Saúde do Acre. A minuta está pronta para adaptação e permanece sem protocolo.

> **Assunto — Dados agregados sobre unidades de saúde, produção assistencial e fila de regulação**
>
> À Secretaria de Estado de Saúde do Acre,
>
> Solicito acesso às bases e aos documentos já existentes sobre a rede assistencial, a produção e a regulação ambulatorial que a SESACRE mantém. Peço a série de janeiro de 2022 até o último período disponível, na granularidade em que os dados já forem produzidos, com os seguintes itens.
>
> 1. Cadastro público das unidades cobertas pelos sistemas estaduais, com CNES, município e código IBGE, tipo, gestão, endereço, coordenadas, situação e período de funcionamento quando disponível.
> 2. Totais mensais agregados de atendimentos e procedimentos por estabelecimento, município e categoria, com identificador CNES ou tabela de correspondência. Incluir, quando já disponível, capacidade e ocupação de leitos com a definição dos denominadores e a lista de unidades cobertas.
> 3. Série agregada da fila de regulação, com estoque, entradas e saídas por período, procedimento, região e classificação de risco conforme os recortes mantidos. Solicito os motivos de saída em agregados, a metodologia dos tempos de espera, as regras de deduplicação e a definição da janela “Último mês”. Solicito também esclarecimento do campo “Municípios” na página de panorama.
> 4. Dicionário dos campos, leiautes, sistemas de origem, periodicidade, datas de corte, cobertura territorial, critérios de revisão e regras de anonimização. Se houver exportação, API documentada ou publicação recorrente para esses dados, solicito o endereço e as condições de acesso e reutilização.
> 5. Endereços ou cópias das versões vigentes de PES, PAS, RDQA, RAG e PRI de interesse estadual, além da referência ao ato vigente que define a vinculação dos municípios às regiões de saúde.
>
> Prefiro CSV, JSON ou XLSX quando já disponíveis. O pedido se restringe a dados públicos e agregados, com as supressões necessárias. CPF, CNS, nomes de pacientes, prontuários e informações clínicas identificáveis ficam fora do escopo. Se parte do material estiver publicada, peço o endereço específico e a competência de cada arquivo. Quando a SESACRE não custodiar um item, solicito a indicação do órgão responsável, se conhecido.
>
> Agradeço a atenção.

## 10. Roadmap proposto e critérios de aceite

| Fase | Entrega | Critério de aceite |
|---|---|---|
| 0. Inventário e protocolo | Catálogo de fontes, dicionário preliminar, pedido à SESACRE e lista de lacunas | IDs estáveis, URLs e estado de evidência por fonte. Custódia e cobertura registradas. |
| 1. Rede e mapa | CNES, malha IBGE, regiões, lista de unidades e cobertura de coordenadas | 22 municípios mapeados na dimensão, CNES preservado como texto, duplicidades e coordenadas sinalizadas. Comparar amostra com consulta oficial. |
| 2. Produção e fila | Séries SIA/SIH/Siaps e snapshots agregados da regulação | Competência visível, classificação SIGTAP consistente, comparação de amostras com as fontes e regras de contagem documentadas. |
| 3. Vigilância e finanças | Mortalidade, nascimentos, imunização, agravos prioritários e execução pública | Denominadores compatíveis, versão e preliminaridade registradas. Repasses, empenho, liquidação e pagamento com medidas próprias. |
| 4. Saúde indígena, ANS e planejamento | Fatos agregados, documentos regionalizados e fichas de metas | Aprovação de granularidade quando aplicável, fontes e recortes explícitos. Sem dependência de identificação individual. |
| 5. Publicação e manutenção | Interface, exportação e catálogo de leitura por agentes | Testes de acesso, auditoria de origem, revisão automática de atualização, repetição de importação sem duplicidade e restauração da última edição válida. |

A fase 1 e o núcleo federal da fase 2 podem avançar enquanto se aguarda a resposta estadual. O monitoramento contínuo da fila depende da estabilidade do painel ou de um extrator oficial. Dados distritais dependem das condições da SESAI e dos DSEI.

## 11. Limitações e pendências

- O trecho final da resposta original ficou fora do histórico retornado. Saúde indígena, ANS, arquitetura, minuta e roadmap nesta edição refletem a consolidação solicitada, com as fontes e decisões declaradas no próprio texto.
- A verificação foi pontual de publicações e catálogos. Faltam validação de arquivos ZIP, dicionários, parâmetros, testes de API e reconciliação de totais por município, unidade e competência.
- A cobertura dos painéis estaduais, disponibilidade de exportação e diferenças de definição entre sistemas exigem confirmação com os responsáveis.
- CNES pode ter atraso cadastral e coordenadas ausentes. Ocupação, operação corrente, horários e acesso territorial exigem fontes complementares.
- Registros administrativos medem eventos, procedimentos, vínculos ou solicitações conforme a base. Totais de pessoas únicas só são publicáveis quando a metodologia da fonte define e sustenta a contagem.
- Séries recentes podem sofrer revisão por atraso de notificação, reclassificação, mudanças de sistema ou consolidação. Recortes com células pequenas exigem proteção contra reidentificação.
- A referência de população e a competência de cada medida precisam estar alinhadas para cálculo de taxas. Em comparações com poucos eventos, mostrar contagens, denominadores e o período agregado.
- Da arquitetura, só o banco da fase 1 foi implantado (ver registro de revisão 1.2); coleta agendada, armazenamento de brutos e interface seguem como proposta. O pedido de acesso permanece como minuta.

## 12. Registro de revisão

| Versão | Data | Mudanças |
|---|---|---|
| 1.0 | 2026-12-03 | Consolidação do histórico acessível, conferência pontual das fontes, métodos e datas, proposta de arquitetura, minuta e roteiro de implantação. |
| 1.1 | 2026-12-03 | Decisão de projeto: Lovable retirado da arquitetura; a interface passa a ser código próprio desenvolvido com Claude Code. |
| 1.2 | 2026-12-03 | Início da fase 1: projeto Supabase `saude-acre` (sa-east-1) com PostGIS; 22 municípios, três regiões, malha IBGE e snapshot do CNES via BR-CNES-API (2.117 estabelecimentos) carregados no esquema `saude`. Migrações em `supabase/migrations/`. Reconciliação com CSV/TabNet e amostra em BR-CNES-CONSULTA pendentes. |
| 1.3 | 2026-12-03 | Qualidade das coordenadas do CNES: tolerância de 1 km na divisa, motivo registrado para os 40 pontos fora do município e 27 pontos geocodificados pelo endereço no Nominatim/OpenStreetMap (7 no nível do número, 20 no nível da rua), com origem marcada. Cobertura de ponto utilizável: 1.911 de 2.117 (90,3%). |
| 1.4 | 2026-12-03 | Geocodificação dos 193 estabelecimentos sem coordenada no CNES: 101 aceitos por regras automáticas (76 no nível do número, 25 no nível da rua), 57 endereços rurais, ribeirinhos ou de rodovia não consultados e 35 rejeitados. Cobertura de ponto utilizável: 2.012 de 2.117 (95,0%). Resultados e rejeições em `dados/`. |
| 1.5 | 2026-12-03 | Classificação dos estabelecimentos: dicionário de tipos de unidade de BR-CNES-API (`/cnes/tipounidades`, 39 tipos) e visão `saude.facility_current` com tipo, grupo de tipo (decisão de projeto), grupo de natureza jurídica, atendimento ambulatorial SUS e registro de desabilitação. Painel em `mapa/index.html` com filtros, indicadores e tabela por município. Dicionário dos motivos de desabilitação pendente. |
| 1.6 | 2026-12-03 | Regiões de saúde: os 22 vínculos município–região foram conferidos nos três documentos "Análise da Situação de Saúde" do PRI (AC-PRI, p. 7, 8 e 7), baixados para `dados/pri/` com hash. A composição confere com a seção 5. Os documentos não citam o ato da CIB que institui as regiões; vigência segue em aberto. |
| 1.7 | 2026-12-03 | Primeiro protótipo navegável da interface em `painel/index.html` (gerado por `scripts/gerar_painel.py` a partir de `dados/`): Visão geral, Rede, Municípios (22 fichas), ficha por unidade, Fila (valores lidos em AC-FILA, não carregados no banco) e Dados e método. Cada bloco exibe fonte e data de consulta. Telefone, e-mail e CNPJ do cadastro não são exibidos. |
| 1.8 | 2026-12-03 | Protótipo: pessoas físicas (natureza jurídica 4000, 351 registros) e 1 registro de código 8885 saem do painel; categoria de quem mantém derivada do código de natureza jurídica (estadual 1023/1112/1147/1236, municipal 1031/1244, federal 1015, empresa 2xxx, sem fins lucrativos 3xxx, pública sem esfera 1000) como decisão de projeto, nomes dos códigos ainda não conferidos na CONCLA (HTTP 403 na consulta automática). Recorte global rede pública / privada / sem fins lucrativos. Mapa refeito com MapLibre GL e fundo OpenStreetMap via OpenFreeMap (depende de internet), agrupamento de pontos, seleção com ficha lateral e lista sincronizada com a área visível. |
| 1.9 | 2026-12-03 | Decisão do usuário: "estadual" e "municipal" no painel passam a ser definidos pela gestão no SUS (campo `tipo_gestao` do CNES: E, M, D), não pela natureza jurídica. A classificação de esfera por código de natureza jurídica da revisão 1.8 foi abandonada; a natureza fica só em três grupos pelo primeiro dígito (1 pública, 2 empresa, 3 sem fins lucrativos). |
| 1.10 | 2026-12-03 | População e leitos. BR-POP: IBGE, API de agregados, estimativa 2026 (agregado 6579, variável 9324; 887.794 hab.) e Censo 2022 (agregado 4709, variável 93; 830.018 hab.), 22 municípios, em `saude.municipality_population` e `dados/populacao_ac_ibge.json`. BR-LEITOS: Portal de Dados Abertos do SUS, Hospitais e Leitos, `Leitos_csv_2026.zip` (atualizado na fonte em 2026-11-20; sha256 8b0ba9e1…), UF AC, competências 202601–202610, 34 hospitais por mês, em `saude.facility_beds` (340 linhas) e `dados/leitos_ac_2026.csv`. Competência 202610: 1.847 leitos existentes, 1.635 SUS, 110 UTI (81 SUS); todos os 34 CNES têm par no cadastro e a gestão coincide. O endpoint `/assistencia-a-saude/hospitais-e-leitos` da API de dados abertos foi descartado: devolve o histórico sem CNES nem competência. Dicionário de variáveis dos leitos ainda não lido. Painel: taxas por habitante, tabela comparativa de municípios e página Leitos. |
| 1.11 | 2026-12-03 | Leitos no mapa (protótipo). Círculos proporcionais (área = quantidade, mesma escala nos três níveis) agregados conforme o zoom: região de saúde, município e hospital; fundo dos municípios colorido pela taxa da região (leitos por mil hab.; UTI por 100 mil hab.), com medida selecionável (existentes, SUS, UTI). No nível hospital, cor = gestão no SUS e vazado = não público. Disponível na página Leitos e no explorador da Rede (modo Leitos). Fonte e competência as mesmas de 1.10 (BR-LEITOS out/2026, BR-POP estimativa 2026, BR-CNES consulta 2026-12-03). Limites: a taxa usa a população de onde o hospital fica, não de quem é atendido; dicionário do arquivo de leitos ainda não lido. |
| 1.12 | 2026-12-03 | Cores e ícones por tipo de unidade (protótipo). Cada um dos 10 grupos de tipo ganhou cor e ícone próprios, usados nos marcadores do mapa, nas listas, nas fichas e no gráfico por tipo. Agrupamentos do mapa passaram a ser anéis com a proporção de cada cor. Seletor no mapa: cor por tipo (padrão) ou cor por gestão no SUS; marcador vazado = privado ou sem fins lucrativos. Decisão do projeto: o ícone identifica o grupo e a cor reforça, porque oito matizes não passam na validação de distinção par a par (inclusive para daltonismo); a legenda e o texto de cada unidade repetem a informação. Sem mudança de dados. |
| 1.13 | 2026-12-03 | Pontos da prefeitura. RB-GEO: Prefeitura de Rio Branco, RBGeo (https://rbgeo.riobranco.ac.gov.br/), camada `localizacao_usf_urap` (shapefile, SIRGAS 2000 / UTM 19S, 59 pontos: 47 USF, 11 URAP, 1 policlínica), arquivo baixado pelo usuário e guardado em `dados/rbgeo_localizacao_usf_urap.zip` (sha256 49ee7663…5de12c); a fonte não informa data (arquivos internos de fev/2025). Sem código CNES: casamento por nome (57) e por endereço (2), registrado em `dados/rbgeo_usf_urap.json`. Resultado frente ao CNES (consulta 2026-12-03): 47 a até ~85 m, 6 entre 170 m e 900 m, 5 a mais de 4 km, 1 com cadastro fora do município. Decisão do projeto: adotar o ponto da prefeitura só nos 6 últimos (CNES 0117382, 2002701, 2003058, 3331946, 4662296, 7565534); os demais seguem com o CNES. Banco: `saude.facility_point_local` e view `facility_point` (migração 0010; carga `supabase/scripts/carga_ponto_rbgeo_2026-12-03.sql`); point_source = 'prefeitura' em 6. Painel: 1.670 de 1.765 com ponto (antes 1.669). Não conferido em imagem ou em campo; as 6 divergências médias ficam em aberto. |
| 1.14 | 2026-12-03 | Fila de regulação (AC-FILA). Como a fonte entrega: a página https://observatorio.saude.ac.gov.br/fila-regulacao/indicadores/ não tem API nem arquivo; os números vêm no próprio HTML (destaques e movimentação no texto; séries em blocos JSON embutidos `data-risco`, `data-procedimentos`, `data-temporal`, `data-municipios`, `data-regionais`, `data-sexo`, `data-faixa`). A consulta individual por CPF/CNS do portal não é usada. Retrato com atualização na fonte em 2026-12-01 03:00, consulta em 2026-12-03: HTML guardado em `dados/fila_regulacao_indicadores_2026-12-03.html` (sha256 69ab5c4c…016ffe) e leitura em `dados/fila_regulacao_2026-12-03.json`. Total 320.805 registros; média 462 dias, mediana 299, máximo 3.535; quebras por risco, regional, sexo e faixa etária somam o total. Banco: `saude.regulation_queue_snapshot`, `_breakdown` (71 linhas) e `_flow` (15 linhas), migração 0011, carga `supabase/scripts/carga_fila_2026-12-03.sql`. Painel: página Fila refeita. Limites da fonte: só os 15 municípios e os 15 procedimentos com mais registros (municípios somam 296.414, 92,4%); Cruzeiro do Sul vem na “Regional Baixo Acre”, em desacordo com AC-PRI; códigos de risco 1 a 4 sem legenda; janelas de movimentação e critério de saída não definidos; série mensal soma 246.358 e parece ser mês de entrada dos registros ainda na fila; sem dicionário; não informa se o município é o de residência. Sem série histórica: retrato único. |
| 1.15 | 2026-12-03 | Coleta automática da fila (AC-FILA). O próprio banco lê a página de indicadores duas vezes por dia (10:00 e 16:00 UTC; 05:00 e 11:00 no Acre) pela função `saude.collect_regulation_queue()`, agendada com pg_cron (`coleta-fila-regulacao`), usando a extensão http. Grava retrato novo só quando a “Última atualização” da fonte muda; confere que risco, regional, sexo e faixa etária somam o total, senão não grava nada. Toda execução fica em `saude.regulation_queue_collect_log` (com o erro, se houver). Migração 0012. Teste em 2026-12-03: com o retrato existente respondeu “sem novidade”; com as tabelas vazias recriou o retrato de 2026-12-01 03:00 idêntico ao carregado à mão (mesmo sha256 do HTML, 71 quebras, 15 movimentos). No primeiro teste a leitura dos blocos JSON falhou e foi corrigida; essa falha está registrada no log (id 2). Limites: se a fonte mudar o formato da página, a coleta registra o erro e não grava; o protótipo estático continua lendo `dados/fila_regulacao_2026-12-03.json`, não o banco. |
| 1.16 | 2026-12-03 | Página “Resumo” no protótipo (`#/resumo`): 12 caixas de pergunta e resposta para gestores, em três blocos (fila de regulação, leitos, rede), cada uma com o número, uma linha de leitura, fonte e data de consulta, e ligação para a página de detalhe. Todos os valores são calculados dos arquivos já carregados (AC-FILA de 01/12/2026, leitos CNES, cadastro CNES de 03/12/2026, população IBGE); nenhum número novo foi introduzido. Menu passa a ocupar linha própria abaixo de 1240 px. Repositório publicado no GitHub (`germanobona/SaudeAcre`, com `vercel.json` servindo `painel/`); criação do projeto na Vercel pendente. O protótipo ainda lê arquivos, não o banco: a caixa só muda quando o painel é regerado. |
| 1.17 | 2026-12-03 | Fila ao vivo no painel. Migração `0013_fila_leitura_publica`: função `public.fila_regulacao()` devolve o retrato mais recente de AC-FILA no mesmo formato do arquivo `dados/fila_regulacao_*.json` (conferido campo a campo com o retrato de 01/12/2026); só agregados já publicados pela SESACRE, só leitura, liberada ao papel `anon`; as tabelas do esquema `saude` continuam fechadas. O painel (Visão geral, Resumo e Fila) busca essa função ao abrir, com a chave publicável do projeto, e indica “lida do banco do projeto”; se a leitura falhar, mantém a cópia embutida e a data de consulta dela. “Consulta” passa a ser a data (hora do Acre) da última coleta sem erro. Leitos e rede continuam vindo dos arquivos. |
| 1.18 | 2026-12-03 | Painel reorganizado em torno das respostas. Menu passa de 7 para 5 itens: Respostas (página inicial, antigas caixas do Resumo), Regiões, Fila de espera, Estrutura (agrupa Panorama, Unidades e mapa, Leitos e Municípios em sub-abas) e Fontes. Nova página `#/regioes`: oito perguntas respondidas para cada região de saúde do PRI e para o estado (população, unidades básicas públicas por 10 mil hab., leitos e leitos SUS por mil hab., UTI por 100 mil hab., municípios sem hospital com leito, pedidos na fila por mil hab. e espera média), com destaque da região em posição menos favorável e lista de pontos de atenção por região. Decisões do projeto: o destaque não é classificação oficial; a fila por região soma só os 15 municípios publicados por AC-FILA, agrupados pelo PRI (não pelo agrupamento da fonte), e a espera regional é a média dos municípios ponderada pelos pedidos; leitos e unidades contam pelo local do estabelecimento. Publicado em `saude-acre.vercel.app`. |
| 1.19 | 2026-12-03 | Carga de BR-SIH (internações pagas pelo SUS). Fonte: AIH reduzida do DATASUS, arquivos `RDAC2508` a `RDAC2607` (competências de ago/2025 a jul/2026, as 12 mais recentes no servidor em 03/12/2026), 59.532 AIH; sha256 de cada arquivo em `dados/sih_ac_agregado.json`. `scripts/agrega_sih.py` lê o formato .dbc sem dependências e grava só agregados: AIH, dias de permanência, valor e óbitos por competência, município de residência, CNES e município do hospital; e AIH e óbitos por capítulo da CID-10. Os arquivos originais (um registro por internação) ficam fora do repositório e do banco. Migração `0014_sih_internacoes` (tabelas `saude.hospital_admission_flow`, `_chapter`, `_file`); carga por `supabase/scripts/carga_sih_2026-12-03.sql`, lendo o agregado do commit `9cdf0af`; totais do banco conferidos com o arquivo (59.532 AIH, 1.720 óbitos, 287.203 dias, R$ 63.263.690). No painel: página Internações, três caixas em Respostas e duas perguntas em Regiões. Limites: unidade é a AIH, não a pessoa; mês é o de processamento; moradores do Acre internados em outros estados não entram (arquivos das outras UF não carregados); totais ainda não comparados com o TabNet. |
| 1.20 | 2026-12-03 | Retrato visual na página inicial (menu: Retrato). Três ideias de síntese calculadas dos dados carregados (parcela dos leitos e das UTIs em Rio Branco frente à parcela da população; internações de moradores do interior feitas em outro município; espera mediana da fila). Mapa do Acre em SVG, por município, com quatro indicadores à escolha (internações fora do município com linhas de fluxo de 60 ou mais AIH, leitos por mil hab., unidades básicas públicas por 10 mil hab., fila por mil hab.), em cinco classes de um matiz com um quinto dos municípios cada; municípios sem dado aparecem hachurados. Pictograma por região (de cada 10 moradores internados, quantos saem da região, arredondado, com o percentual exato ao lado) e faixa de 12 meses para a espera mediana (mês de 30,4 dias). As 15 caixas de pergunta seguem abaixo. As frases de síntese e as classes do mapa são decisão do projeto; os valores vêm de CNES, leitos, BR-SIH, AC-FILA e IBGE, com fonte e data em cada bloco. |
| 1.21 | 2026-12-03 | Mapa de fluxos do Retrato redesenhado para mostrar o sentido: cada caminho começa claro no município de residência (círculo vazado) e termina em seta no município da internação (círculo cheio, proporcional ao total recebido de outros municípios do Acre). Clicar em um município isola os caminhos dele (de 10 AIH ou mais), com os números no mapa e uma frase com saídas e entradas; rótulos que colidiriam ficam só na dica. Sem dado novo: mesmos agregados de BR-SIH. |
| 1.22 | 2026-12-04 | Nova área: notícias sobre a saúde do Acre (método de vigilância baseada em eventos: lista fechada de fontes, coleta por feed, filtro, classificação, síntese). Migração `0015_noticias_coleta`: tabelas `saude.news_source`, `saude.news_item` e `saude.news_collect_log`; função `saude.collect_news()` agendada com pg_cron (`coleta-noticias`, a cada 30 minutos), sem uso de modelo de linguagem. Grava título, link, data da fonte e o trecho que o feed divulga (até 600 caracteres), e marca como relevante o que passa num filtro de palavras (termos de saúde nas fontes do Acre; menção ao Acre nas fontes nacionais de saúde). Feeds conferidos em 2026-12-04 (respondiam e traziam itens da semana), 14 fontes: Agência de Notícias do Acre/Saúde e Prefeitura de Rio Branco (oficiais); Assembleia Legislativa (controle); G1 Acre, ac24horas, A Gazeta do Acre, ContilNet, Juruá em Tempo, O Alto Acre, Notícias da Hora e Yaco News (imprensa); Agência Brasil/Saúde, Agência Fiocruz e G1 Saúde (nacionais). Sem feed utilizável nessa data: SESACRE (último item de 2020), Ministério da Saúde, MPAC, TJAC, MPF-AC, TCE-AC e Juruá Online. Primeira coleta: 340 itens lidos, 48 marcados como relevantes, nenhuma fonte com falha. Limites: o filtro de palavras deixa passar notícias policiais e de acidentes que citam hospital; ac24horas e ContilNet publicam mais do que o feed guarda entre leituras, então pode haver perda; número citado em notícia é alegação da fonte, não entra nos indicadores do painel. Classificação por região, tema e situação ainda não feita. |
| 1.23 | 2026-12-04 | Classificação das notícias (primeira rodada). Migração `0016_noticias_classificacao`: tabelas `saude.news_classification` (se trata de saúde, até três temas, tipo de situação, abrangência, resumo próprio de uma frase, unidades citadas, números alegados pela fonte e rótulo de evento), `saude.news_item_municipality` (ligação com os municípios e, por eles, com as regiões de saúde) e `saude.news_classify_run` (registro de cada rodada com o volume de texto lido e escrito). Listas fechadas: 16 temas e 13 tipos de situação, como decisão de projeto. Rodada 1, feita por modelo de linguagem (claude-fable-5-2) em sessão, sob demanda, lendo só título e até 380 caracteres do trecho: 55 notícias, 24.570 caracteres lidos e 7.827 gravados; 35 tratam de saúde e 20 são ruído do filtro de palavras (crime, acidente, citação de passagem), 14 delas do G1 Acre. Das 35: 18 municipais, 13 estaduais, 1 regional, 1 nacional e 2 de fora do Acre; por região de saúde, 12 no Baixo Acre e Purus, 5 no Juruá e Tarauacá/Envira e 2 no Alto Acre. Cinco eventos rotulados, quatro deles com duas notícias cada. Limites: a classificação não foi revisada por pessoa; a abrangência e os municípios vêm só do que o título e o trecho dizem; as unidades citadas ainda não estão ligadas ao CNES; os números alegados não foram conferidos na fonte original e não entram nos indicadores do painel; o ContilNet republica a mesma notícia em dois endereços, o que gera item repetido. Correções na coleta: tempo de conexão passa de 1 para 5 segundos (o Notícias da Hora falhou duas vezes) e o rodapé do feed da Prefeitura de Rio Branco passa a ser retirado do trecho. |
| 1.24 | 2026-12-04 | Notícias: duas fontes novas, a pedido do usuário (migração `0017_noticias_cosems_agencia_geral`). Cosems-AC (<https://cosemsac.org.br/feed/>, só saúde; conferido em 2026-12-04, último item de 2026-07-02) e o feed geral da Agência de Notícias do Acre (<https://agencia.ac.gov.br/feed/>, com filtro de palavras), que complementa a editoria Saúde já coletada. As fontes só de saúde passam a ser lidas primeiro, para que a notícia presente nos dois feeds da Agência fique marcada como relevante. Total: 16 fontes; tempo por fonte de 8 para 7 segundos. Conferido também: a página <https://saude.ac.gov.br/noticias/> segue parada (item mais recente de 2020-03-11) e fica fora; <https://www.riobranco.ac.gov.br/noticias2/> já era coberta pelo feed geral da prefeitura. Primeira leitura das novas fontes sem falha: 10 itens do Cosems-AC (de 2026-05-06 a 2026-07-02, todos relevantes, ainda não classificados) e 10 do feed geral da Agência (1 relevante). |
| 1.25 | 2026-12-04 | Página “Notícias” no painel (`#/noticias`, sétimo item do menu). Migração `0018_noticias_leitura_publica`: função `public.noticias_saude()`, só leitura, liberada ao papel `anon`, devolve as notícias classificadas como de saúde (título, endereço, data e fonte, que já são públicos na origem, e o que o projeto produziu: resumo, temas, situação, abrangência, municípios, unidades citadas e números alegados); o trecho copiado do feed não é exposto; notícia repetida pela mesma fonte com o mesmo título aparece uma vez. As tabelas do esquema `saude` continuam fechadas. A página lê do banco ao abrir, sem cópia no arquivo; se a leitura falhar, avisa. Traz: filtros por período (7 dias, 30 dias, tudo), tema, situação e tipo de fonte; contagem por região de saúde, que também filtra; barras por tema e por situação; assuntos com mais de uma notícia; lista com resumo, números citados (marcados como não conferidos), fonte, data e municípios; e a lista das fontes acompanhadas. Aviso fixo no topo: classificação por modelo de linguagem, sem revisão por pessoa. Segunda rodada de classificação (12 notícias: 10 do Cosems-AC, 1 do feed geral da Agência e 1 do ContilNet; 5.456 caracteres lidos, 1.927 gravados). Estado em 2026-12-04, 11:18 (hora do Acre): 46 notícias de saúde exibidas, 20 descartadas, nenhuma aguardando classificação. Conferido no navegador em tela larga e de celular, sem erro no console. |
| 1.26 | 2026-12-04 | Classificação diária agendada. A coleta dos feeds segue a cada 30 minutos (feita pelo banco, sem modelo de linguagem); a classificação passa a rodar uma vez por dia, por volta das 07:09 no horário do computador do usuário, como tarefa agendada do aplicativo Claude (`saude-acre-classificar-noticias`, fora do repositório, em `~/.claude/scheduled-tasks/`). Só roda com o aplicativo aberto e o computador ligado; se estiver fechado, roda na abertura seguinte. Teto de 80 notícias por rodada; lê só título e até 380 caracteres do trecho; cada rodada grava o volume em `saude.news_classify_run`. Medição que embasou a decisão (2,3 horas em 2026-12-04): ContilNet publicou 41 itens num feed que guarda 10, ac24horas 18 num que guarda 20, por isso a coleta não foi reduzida para diária. |
| 1.27 | 2026-12-04 | Classificação automática sem depender do aplicativo Claude. Migração `0019_noticias_classificacao_automatica` e função de borda `classificar-noticias` (`supabase/functions/`). Todo dia às 07:00 de Rio Branco o agendador do banco (`classificacao-noticias`, até quatro lotes de 40 notícias com 10 minutos de intervalo) chama a função, que lê as pendentes, pede a classificação à API da Anthropic (modelo `claude-haiku-5-5`, saída presa às listas fechadas de tema, situação, abrangência e municípios) e grava. Lote sem pendente não chama a API. Cada rodada grava em `saude.news_classify_run` os tokens de entrada e saída informados pela API (colunas novas `input_tokens` e `output_tokens`). A chave da API fica só no segredo `ANTHROPIC_API_KEY` da função, cadastrado pelo usuário; a cobrança é por uso, na conta do Console da Anthropic, separada da assinatura. Proteção: a função só trabalha com um bilhete de uso único criado pelo agendador (`saude.news_job_token`, vale 10 minutos); chamada de fora sem bilhete é recusada antes de ler o banco ou chamar a API (testado em 2026-12-04: bilhete falso devolve 401). O esquema `saude` continua fechado; a função usa duas funções de banco liberadas só ao papel de serviço. Primeira rodada pela função em 2026-12-04 (rodada 3 em `saude.news_classify_run`): 1 notícia, 2.766 tokens de entrada e 320 de saída, cerca de US$ 0,0004 pela tabela do modelo (US$ 0,10 e US$ 0,50 por milhão de tokens, consultada em 2026-12-04); a maior parte da entrada é a instrução fixa, então o custo por notícia cai em lotes maiores, ainda não medidos. Com a rodada confirmada, a tarefa do aplicativo Claude da revisão 1.26 foi pausada no mesmo dia. Limites: classificação sem revisão humana; notícia que o modelo devolver fora das regras fica pendente para a rodada seguinte. |
