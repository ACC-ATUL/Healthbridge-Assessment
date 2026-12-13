-- stg_providers: one row per provider (NPI). network_status is replaced by the boolean is_in_network.

with source as (

    select * from {{ source('raw', 'providers') }}

),

renamed as (

    select
        npi,
        provider_name,
        specialty,
        upper(provider_type)                         as provider_type,
        city,
        state,
        accepting_new_patients,
        star_rating,
        (upper(network_status) = 'IN_NETWORK')       as is_in_network

    from source

)

select * from renamed
