# Roadmap

Lista de trabalho incremental do projeto. Cada dia (ou sessão de trabalho) marca
um item como feito e faz commit + push antes de sair. Não pule itens: a ordem
importa (marts dependem da staging, testes dependem dos marts existirem).

Antes de começar cada sessão: `git pull`, depois `DBT_PROFILES_DIR=. dbt build`
pra confirmar que o estado atual ainda passa, só então seguir pro próximo item.

- [x] Scaffold do projeto (dbt_project.yml, profiles.yml, requirements.txt)
- [x] Seeds sintéticos (scripts/generate_seed_data.py) + schema/tests da raw
- [x] Camada de staging completa (stg_olist__*, um por seed) + testes genéricos
- [x] `dim_customers`, `dim_sellers` (models/marts) — dimensões simples, direto da staging
- [x] `dim_products` — junta categoria já traduzida, adiciona `product_size_category` (pequeno/médio/grande por volume) como exemplo de lógica de negócio num mart
- [x] `dim_date` — calendário gerado com `dbt_utils.date_spine` (adicionar o pacote `dbt-labs/dbt_utils` em `packages.yml`)
- [x] `fct_order_items` (grão: item do pedido) — liga a `dim_products`/`dim_sellers`, preço e frete
- [x] `fct_orders` (grão: pedido) — agrega pagamento e nota, calcula tempo de entrega e atraso vs. estimativa
- [x] Testes de negócio (`tests/` singulares): nenhum valor de pedido negativo, nenhuma entrega com data anterior à compra, soma de `fct_order_items` por pedido bate com `fct_orders`
- [x] `analyses/` com as perguntas de negócio (receita mensal, curva ABC de categoria, taxa de atraso por estado) — mesma ideia do `sql-server-vendas-analytics`, mas em dbt
- [x] GitHub Actions: workflow rodando `dbt build` a cada push (já cobre `seed`, já que `dbt build` resolve seeds/models/tests na mesma DAG)
- [x] `dbt docs generate` + publicar os docs estáticos (GitHub Pages ou só documentar como gerar localmente)
- [x] Exemplo de model incremental (`fct_order_items` como `materialized='incremental'`, com `is_incremental()`)
- [x] Exemplo de snapshot (SCD tipo 2) — ex.: histórico de mudança de `order_status`
- [x] README final: diagrama de lineage (dbt gera automaticamente), seção "por que dbt em vez de só SQL cru", comparação com o `olist-etl-powerbi` (mesma origem de dados, abordagem diferente: Python imperativo vs. SQL declarativo)
- [x] `dim_date` sem teste de unicidade/relationship: adicionar `unique`/`not_null` em `date_key` e cobrir os campos derivados (ano, mês, trimestre) com `accepted_values` onde fizer sentido
- [x] Mart de granularidade mensal (`fct_monthly_revenue` ou semelhante) agregando `fct_orders` por `dim_date`, pra não repetir o group by das `analyses/` em todo lugar que precisar do número
- [x] Teste de freshness/volume nos seeds (ex.: `dbt_utils.recency` ou um teste simples de contagem mínima de linhas por seed) pra pegar regressão caso o gerador sintético mude
- [x] Teste de distribuição em `fct_orders.order_status` (ex.: `accepted_values` + alerta se algum status ficar com 0 linhas) pra pegar regressão no mix de status gerado pelo seed sintético
- [x] Macro genérica pra tolerância monetária (hoje `assert_order_items_total_matches_payment` e `assert_monthly_revenue_matches_orders` repetem o mesmo `abs(diff) > 0.01` em SQL solto) — extrair pra um macro reutilizável
- [x] Teste unitário (`dbt_unit_testing` ou `unit_tests:` nativo do dbt 1.8+) pra lógica de negócio isolada, ex.: `product_size_category` em `dim_products` ou o cálculo de atraso em `fct_orders`, sem depender dos seeds inteiros
- [ ] CI falhando silenciosamente em erro de parsing do dbt (ex.: YAML inválido em algum `schema.yml`): hoje só `dbt build` roda no workflow; adicionar um `dbt parse` ou `dbt compile` antes, com mensagem de erro mais direta, pra não precisar ler o log inteiro do build pra achar um erro de YAML
- [ ] Mais um caso de teste unitário: `fct_order_items` incremental (`is_incremental()`) hoje não tem nenhuma cobertura de unit test pro filtro `order_purchase_date_key >= max(...)` — vale isolar essa lógica também, já que é a parte mais fácil de quebrar sem perceber num refactor

