-- stg_grievances: one row per member grievance / appeal.

with source as (

    select * from {{ source('raw', 'grievances') }}

),

renamed as (

    select
        grievance_id,
        member_id,
        filed_date,
        upper(category)                                        as category,
        description,
        upper(status)                                          as status,
        resolution_date,
        satisfaction_score,

        -- derived columns
        (upper(status) <> 'RESOLVED')                          as is_open,
        (upper(status) = 'ESCALATED')                          as is_escalated,
        datediff('day', filed_date, resolution_date)           as days_to_resolve

    from source

)

select * from renamed
