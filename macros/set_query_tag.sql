{#-
  T-18: override dbt's built-in set_query_tag.

  dbt calls set_query_tag() before it builds each model / seed / snapshot and passes the value it returns to
  unset_query_tag() afterwards. We set the Snowflake session QUERY_TAG to  dbt_healthbridge_<model name>  and
  RETURN THE ORIGINAL TAG so that dbt can restore it. Use it later to find the queries of each model in
  QUERY_HISTORY and to attribute warehouse cost per model.
-#}
{% macro set_query_tag() -%}

    {%- set new_query_tag = 'dbt_healthbridge_' ~ model.name -%}
    {%- set original_query_tag = get_current_query_tag() -%}

    {{ log("Setting query_tag to '" ~ new_query_tag ~ "'. Will reset to '" ~ original_query_tag ~ "' after materialization.") }}
    {%- do run_query("alter session set query_tag = '{}'".format(new_query_tag)) -%}

    {{ return(original_query_tag) }}

{%- endmacro %}
