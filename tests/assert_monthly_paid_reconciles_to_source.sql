-- T-24 singular test #2: the total paid in mart_claims_monthly equals the total paid in RAW.CLAIMS (within 50 cents).
--
-- What would make this test FAIL?
--   * a source file loaded twice: RAW has duplicate claim_ids, stg_claims keeps one per claim_id, so the mart total
--     is LOWER than the raw total (this is exactly the kind of problem the test exists to catch);
--   * rows loaded into RAW after dbt last ran (for example the claims task / new daily files);
--   * a model that filters rows, or a join that drops or repeats claims;
--   * a mart that is empty (the NULL check below makes that fail loudly instead of passing silently).
with mart as (

    select sum(paid_amount) as paid_total from {{ ref('mart_claims_monthly') }}

),

source_total as (

    select sum(paid_amount) as paid_total from {{ source('raw', 'claims') }}

)

select
    mart.paid_total                                   as mart_paid_total,
    source_total.paid_total                           as raw_paid_total,
    abs(mart.paid_total - source_total.paid_total)    as difference
from mart
cross join source_total
where mart.paid_total is null
   or source_total.paid_total is null
   or abs(mart.paid_total - source_total.paid_total) > 0.50
