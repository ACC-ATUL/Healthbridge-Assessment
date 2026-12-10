-- fct_quality_measures: one row per member and measure (measure_id is the key).

with measures as (

    select * from {{ ref('stg_quality_measures') }}

),

final as (

    select
        measure_id,
        member_id,
        measure_code,
        measure_name,
        measurement_year,
        numerator_met,
        denominator_eligible,
        care_gap_open,
        last_service_date,
        outreach_count,
        outreach_attempted
    from measures

)

select * from final
