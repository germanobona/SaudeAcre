# Saúde no Acre

Protótipo de painel sobre a rede de saúde do Acre, feito só com fontes oficiais (CNES, Portal de Dados Abertos do SUS, IBGE, SESACRE, Prefeitura de Rio Branco).

- `painel/index.html`: o painel, um arquivo único gerado por `python3 scripts/gerar_painel.py` a partir de `dados/`.
- `saude-do-acre.md`: catálogo de fontes, regras do projeto e registro de revisões (o que foi consultado, quando e como).
- `supabase/`: migrações e cargas do banco (esquema `saude`).
- `dados/`: retratos das fontes, com data de consulta. A extração bruta do CNES não é versionada (contém telefone, e-mail e CNPJ); o gerador precisa dela para refazer o painel.

Todo número do painel traz fonte, data de consulta e período. É um protótipo: não é publicação oficial do governo.
