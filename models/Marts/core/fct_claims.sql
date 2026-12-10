-- fct_claims: one row per claim. Grain = claim_id. Both joins are LEFT joins (every claim must stay) and both
-- lookup tables are unique on the join key, so the join cannot multiply rows.

with claims as (

    select * from {{ ref('stg_claims') }}

),

authorizations as (

    select auth_id, auth_status from {{ ref('stg_authorizations') }}

),

denial_reasons as (

    select * from {{ ref('denial_reason_mapping') }}

),

final as (

    select
        c.claim_id,
        c.member_id,
        c.npi,
        c.service_date,
        c.service_month,
        c.discharge_date,
        c.claim_type,
        c.claim_status,
        c.is_denied,
        c.denial_reason,
        c.primary_dx,
        c.procedure_code,
        c.place_of_service,
        c.billed_amount,
        c.allowed_amount,
        c.paid_amount,
        c.discount_amount,
        c.length_of_stay_days,
        c.auth_id,
        a.auth_status,                      -- NULL when the claim has no authorization
        d.denial_category,                  -- NULL when the claim is not denied
        d.is_appealable                     -- NULL when the claim is not denied

    from claims c
    left join authorizations a on a.auth_id        = c.auth_id
    left join denial_reasons d on d.denial_reason  = c.denial_reason

)

select * from final
