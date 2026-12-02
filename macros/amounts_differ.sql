{% macro amounts_differ(expression_a, expression_b, tolerance=0.01) %}

{#
    Compara dois valores monetários com tolerância de arredondamento, em vez de
    igualdade exata. `assert_order_items_total_matches_payment` e
    `assert_monthly_revenue_matches_orders` repetiam o mesmo `abs(diff) > 0.01`
    em SQL solto; centraliza aqui pra não dessincronizar a tolerância entre eles.
#}

abs({{ expression_a }} - {{ expression_b }}) > {{ tolerance }}

{% endmacro %}
