{#-
  T-18: override dbt's built-in generate_schema_name.

  dbt's default returns  <profile schema>_<custom schema>  (e.g. CURATED_ANALYTICS).
  We want EXACTLY the custom schema name that is configured (CURATED / ANALYTICS), and the profile
  schema only when a model has no custom schema configured.
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}

{%- endmacro %}
