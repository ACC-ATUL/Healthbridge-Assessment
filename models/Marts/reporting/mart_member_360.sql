-- mart_member_360: ONE ROW PER MEMBER (500). Single member-centric view for care managers.
--
-- WATCH THE GRAIN: claims (per claim), pharmacy (per fill), measures (per measure), grievances and calls are all
-- different grains. Joining them directly to each other would repeat rows and inflate every total.
-- So each source is first summarised to ONE ROW PER MEMBER, then joined to dim_member.

with members as (

    select * from {{ ref('dim_member') }}

),

claims as (

    select
        member_id,
        count(*)                                                          as total_claims,
        sum(billed_amount)                                                as total_billed,
        sum(paid_amount)                                                  as total_paid,
        sum(case when is_denied then 1 else 0 end)                        as denied_claims,
        sum(case when claim_type = 'INPATIENT' then 1 else 0 end)         as inpatient_claims,
        max(service_date)                                                 as last_service_date
    from {{ ref('fct_claims') }}
    group by member_id

),

pharmacy as (

    select
        member_id,
        count(*)                                                          as rx_fills,
        sum(paid_amount)                                                  as rx_paid,
        sum(case when is_off_formulary then 1 else 0 end)                 as off_formulary_fills
    from {{ ref('fct_pharmacy_claims') }}
    group by member_id

),

quality as (

    select
        member_id,
        sum(case when care_gap_open then 1 else 0 end)                    as open_care_gaps,
        sum(case when numerator_met then 1 else 0 end)                    as measures_met,
        sum(case when denominator_eligible then 1 else 0 end)             as eligible_measures
    from {{ ref('fct_quality_measures') }}
    group by member_id

),

grievances as (

    select
        member_id,
        count(*)                                                          as total_grievances,
        sum(case when is_open then 1 else 0 end)                          as open_grievances,
        avg(satisfaction_score)                                           as avg_satisfaction_score
    from {{ ref('stg_grievances') }}
    group by member_id

),

calls as (

    select
        member_id,
        count(*)                                                          as total_calls,
        avg(call_duration_minutes)                                        as avg_call_minutes
    from {{ ref('stg_call_center_notes') }}
    group by member_id

),

final as (

    select
        m.member_id,

        -- member attributes
        m.plan_name,
        m.plan_tier,
        m.county,
        m.region,
        m.age_band,
        m.is_active,
        m.chronic_condition_count,
        m.risk_score,
        m.risk_tier,

        -- claims (members with no claims stay in the table with zeros)
        coalesce(c.total_claims, 0)                                       as total_claims,
        coalesce(c.total_billed, 0)                                       as total_billed,
        coalesce(c.total_paid, 0)                                         as total_paid,
        coalesce(c.denied_claims, 0)                                      as denied_claims,
        coalesce(round(c.denied_claims * 1.0 / nullif(c.total_claims, 0), 4), 0)   as denial_rate,
        coalesce(c.inpatient_claims, 0)                                   as inpatient_claims,
        c.last_service_date                                               as last_service_date,

        -- pharmacy
        coalesce(p.rx_fills, 0)                                           as rx_fills,
        coalesce(p.rx_paid, 0)                                            as rx_paid,
        coalesce(p.off_formulary_fills, 0)                                as off_formulary_fills,

        -- quality
        coalesce(q.open_care_gaps, 0)                                     as open_care_gaps,
        coalesce(q.measures_met, 0)                                       as measures_met,
        coalesce(q.eligible_measures, 0)                                  as eligible_measures,
        coalesce(round(100.0 * q.measures_met / nullif(q.eligible_measures, 0), 2), 0)   as closure_rate_pct,

        -- member experience
        coalesce(g.total_grievances, 0)                                   as total_grievances,
        coalesce(g.open_grievances, 0)                                    as open_grievances,
        round(g.avg_satisfaction_score, 2)                                as avg_satisfaction_score,   -- NULL = no rated grievance (0 would read as "very unhappy")
        coalesce(k.total_calls, 0)                                        as total_calls,
        coalesce(round(k.avg_call_minutes, 2), 0)                         as avg_call_minutes,

        -- the T-12 rule: more than 3 open care gaps AND a risk score above 2.0
        (coalesce(q.open_care_gaps, 0) > 3 and m.risk_score > 2.0)        as needs_care_outreach

    from members m
    left join claims     c on c.member_id = m.member_id
    left join pharmacy   p on p.member_id = m.member_id
    left join quality    q on q.member_id = m.member_id
    left join grievances g on g.member_id = m.member_id
    left join calls      k on k.member_id = m.member_id

)

select * from final
