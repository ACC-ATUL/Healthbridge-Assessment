-- stg_pharmacy_claims: one row per rx_claim_id (latest load_timestamp wins).
-- paid_per_day divides by days_supply with a guard, so a days_supply of 0 gives NULL, not a division-by-zero error.

with source as (

    select * from {{ source('raw', 'pharmacy_claims') }}

),

renamed as (

    select
        rx_claim_id,
        member_id,
        prescriber_npi,
        fill_date,
        ndc_code,
        drug_name,
        drug_class,
        days_supply,
        billed_amount,
        paid_amount,
        upper(formulary_status)                                        as formulary_status,
        generic_available,

        -- derived columns
        date_trunc('month', fill_date)                                 as fill_month,
        round(paid_amount / nullif(days_supply, 0), 2)                 as paid_per_day,
        (upper(formulary_status) = 'OFF_FORMULARY')                    as is_off_formulary,
        (upper(formulary_status) = 'PRIOR_AUTH')                       as requires_prior_auth,

        load_timestamp

    from (
        select
            *,
            row_number() over (partition by rx_claim_id order by load_timestamp desc) as _row_num
        from source
    )
    where _row_num = 1

)

select * from renamed
