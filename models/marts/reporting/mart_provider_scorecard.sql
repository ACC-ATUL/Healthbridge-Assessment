-- mart_provider_scorecard: one row per provider (all 100). Providers without claims show zeros (LEFT join).

with providers as (

    select * from {{ ref('dim_provider') }}

),

claims as (

    select
        npi,
        count(*)                                                          as claim_count,
        count(distinct member_id)                                         as distinct_members,
        sum(paid_amount)                                                  as total_paid,
        sum(case when is_denied then 1 else 0 end)                        as denied_claims
    from {{ ref('fct_claims') }}
    group by npi

),

final as (

    select
        p.npi,
        p.provider_name,
        p.specialty,
        p.provider_type,
        p.city,
        p.is_in_network,
        p.star_rating,
        p.rating_band,
        coalesce(c.claim_count, 0)                                        as claim_count,
        coalesce(c.distinct_members, 0)                                   as distinct_members,
        coalesce(c.total_paid, 0)                                         as total_paid,
        coalesce(c.denied_claims, 0)                                      as denied_claims,
        coalesce(round(c.denied_claims * 1.0 / nullif(c.claim_count, 0), 4), 0)   as denial_rate
    from providers p
    left join claims c on c.npi = p.npi

)

select * from final
