-- T-24 singular test #3: stg_members must not contain any PHI column.
-- Looks the columns of the built table up in the database's INFORMATION_SCHEMA and returns any forbidden column found.
{% set rel = ref('stg_members') %}

select
    column_name
from {{ rel.database }}.information_schema.columns
where upper(table_schema) = upper('{{ rel.schema }}')
  and upper(table_name)   = upper('{{ rel.identifier }}')
  and upper(column_name) in ('FIRST_NAME', 'LAST_NAME', 'DATE_OF_BIRTH')
