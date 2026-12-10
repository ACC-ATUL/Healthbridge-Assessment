-- dim_provider: one row per provider (100) plus a star-rating band.

with providers as (

    select * from {{ ref('stg_providers') }}

),

final as (

    select
        *,
        case
            when star_rating >= 4.5 then 'Excellent'
            when star_rating >= 4.0 then 'Good'
            when star_rating >= 3.0 then 'Fair'
            else 'Poor'
        end as rating_band
    from providers

)

select * from final
