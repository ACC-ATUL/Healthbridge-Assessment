-- mart_claims_monthly: one row per service month and claim type (12 months x 3 claim types = 36 rows).

with claims as (

    select * from {{ ref('fct_claims') }}

),

final as (

    select
        c.service_month,
        c.claim_type,
        count(*)                                                          as claim_count,
        sum(c.billed_amount)                                              as billed_amount,
        sum(c.allowed_amount)                                             as allowed_amount,
        sum(c.paid_amount)                                                as paid_amount,
        sum(case when c.is_denied then 1 else 0 end)                      as denied_claims,
        round(sum(case when c.is_denied then 1 else 0 end) * 1.0 / nullif(count(*), 0), 4)   as denial_rate,
        round(avg(c.paid_amount), 2)                                      as avg_paid_per_claim
    from claims c
    group by c.service_month, c.claim_type

)

select * from final
