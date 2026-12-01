{% macro monetary_difference_exceeds_tolerance(value_a, value_b, tolerance=0.01) %}

{#
    Centraliza a comparação "diferença absoluta acima da tolerância" usada nos
    testes singulares que batem dois valores monetários agregados de formas
    diferentes (ex.: soma de item vs. payment_value, receita mensal vs. receita
    por pedido). Antes o `abs(diff) > 0.01` estava duplicado em
    assert_order_items_total_matches_payment.sql e
    assert_monthly_revenue_matches_orders.sql — mudar a tolerância de
    arredondamento exigia editar os dois arquivos.
#}

abs({{ value_a }} - {{ value_b }}) > {{ tolerance }}

{% endmacro %}
