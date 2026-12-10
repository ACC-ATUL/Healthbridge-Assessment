-- stg_members: one row per member. 1:1 with RAW.MEMBERS. NO PHI: first_name, last_name and
-- date_of_birth are deliberately NOT selected (dbt runs as SYSADMIN, which sees them masked anyway).
-- The plan tier is NOT derived here: it comes from the plan_mapping seed in dim_member (T-21).

with source as (

    select * from {{ source('raw', 'members') }}

),

renamed as (

    select
        member_id,
        plan_id,
        plan_name,
        county,
        state,
        enrollment_date,
        disenrollment_date,
        chronic_conditions,
        risk_score,
        pcp_npi,
        language_preference,

        -- standardise gender to M / F / U (anything else becomes U)
        case when upper(gender) in ('M', 'F') then upper(gender) else 'U' end           as gender,

        -- still enrolled?
        (disenrollment_date is null)                                                    as is_active,

        -- age from the YEAR of birth only (project variable reference_year, see dbt_project.yml)
        {{ var('reference_year', 2026) }} - year(date_of_birth)                         as age_years,

        -- number of chronic conditions = number of comma separated ICD-10 codes
        case
            when chronic_conditions is null or trim(chronic_conditions) = '' then 0
            else length(chronic_conditions) - length(replace(chronic_conditions, ',', '')) + 1
        end                                                                             as chronic_condition_count,

        -- condition flags (ICD-10 prefixes)
        coalesce(chronic_conditions, '') like '%E11%'                                   as has_diabetes,
        coalesce(chronic_conditions, '') like '%I10%'                                   as has_hypertension,
        coalesce(chronic_conditions, '') like '%N18%'                                   as has_ckd,
        coalesce(chronic_conditions, '') like '%J44%'                                   as has_copd,
        coalesce(chronic_conditions, '') like '%I50%'                                   as has_heart_failure,
        coalesce(chronic_conditions, '') like '%F32%'                                   as has_depression,
        coalesce(chronic_conditions, '') like '%E78%'                                   as has_hyperlipidemia

    from source

)

select * from renamed
