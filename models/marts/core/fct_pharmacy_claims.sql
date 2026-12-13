-- fct_pharmacy_claims: one row per fill (rx_claim_id), enriched with therapeutic_area from the drug_class_mapping seed.

with fills as (

    select * from {{ ref('stg_pharmacy_claims') }}

),

drug_classes as (

    select * from {{ ref('drug_class_mapping') }}

),

final as (

    select
        f.rx_claim_id,
        f.member_id,
        f.prescriber_npi,
        f.fill_date,
        f.fill_month,
        f.drug_name,
        f.drug_class,
        d.therapeutic_area,
        f.days_supply,
        f.billed_amount,
        f.paid_amount,
        f.paid_per_day,
        f.formulary_status,
        f.is_off_formulary,
        f.requires_prior_auth,
        f.generic_available

    from fills f
    left join drug_classes d on d.drug_class = f.drug_class

)

select * from final
