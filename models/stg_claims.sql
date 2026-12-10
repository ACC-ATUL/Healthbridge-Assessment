-- stg_claims: one row per claim_id. De-duplicates claim_id (a file loaded twice creates duplicates in RAW):
-- the row with the LATEST load_timestamp wins.

with source as (

    select * from {{ source('raw', 'claims') }}

),

renamed as (

    select
        claim_id,
        member_id,
        npi,
        service_date,
        discharge_date,
        upper(claim_type)                                              as claim_type,
        primary_dx,
        procedure_code,
        place_of_service,
        billed_amount,
        allowed_amount,
        paid_amount,
        upper(claim_status)                                            as claim_status,
        nullif(trim(denial_reason), '')                                as denial_reason,
        auth_id,

        -- derived columns
        year(service_date)                                             as service_year,
        date_trunc('month', service_date)                              as service_month,
        (upper(claim_status) = 'DENIED')                               as is_denied,
        (auth_id is not null)                                          as has_auth,
        billed_amount - allowed_amount                                 as discount_amount,
        case
            when upper(claim_type) = 'INPATIENT'
                then datediff('day', service_date, discharge_date)
        end                                                            as length_of_stay_days,

        load_timestamp

    from (
        select
            *,
            row_number() over (partition by claim_id order by load_timestamp desc) as _row_num
        from source
    )
    where _row_num = 1

)

select * from renamed
