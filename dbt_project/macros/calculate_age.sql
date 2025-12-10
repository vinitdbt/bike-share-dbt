{% macro compute_age(birth_year_column) %}
    extract('year' from current_timestamp) - {{ birth_year_column }}
{% endmacro %}
