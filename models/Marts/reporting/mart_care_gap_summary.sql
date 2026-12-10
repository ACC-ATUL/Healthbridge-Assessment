-- mart_care_gap_summary: one row per HEDIS / Stars measure (8 rows).
-- closure_rate_pct = members who met the numerator / eligible members, as a percentage.

with measures as (

    select * from {{ ref('fct_quality_measures') }}

),

final as (

    select
        measure_code,
        measure_name,
        sum(case when denominator_eligible then 1 else 0 end)             as eligible_members,
        sum(case when numerator_met then 1 else 0 end)                    as measures_met,
        sum(case when care_gap_open then 1 else 0 end)                    as open_gaps,
        round(100.0 * sum(case when numerator_met then 1 else 0 end)
              / nullif(sum(case when denominator_eligible then 1 else 0 end), 0), 2)   as closure_rate_pct,
        round(avg(case when care_gap_open then outreach_count end), 2)    as avg_outreach_on_open_gaps
    from measures
    group by measure_code, measure_name

)

select * from final
