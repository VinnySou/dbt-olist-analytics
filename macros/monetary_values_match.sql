{% macro monetary_values_match(value_a, value_b, tolerance=0.01) %}

{#
    Gera a expressão booleana usada nos testes singulares que comparam dois
    totais monetários calculados de formas diferentes (ex.: soma de itens vs.
    payment_value, receita mensal vs. receita agregada de fct_orders).
    Centraliza a tolerância de arredondamento (1 centavo por padrão) num só
    lugar, em vez de repetir `abs(a - b) > 0.01` em cada teste.

    Retorna true quando a diferença excede a tolerância, ou seja, quando o
    teste deve falhar para aquela linha.
#}

abs({{ value_a }} - {{ value_b }}) > {{ tolerance }}

{% endmacro %}
