-- stg_call_center_notes: one row per call centre note.
-- SENTIMENT and SUMMARY are NOT carried: they are intentionally empty in RAW (targets of the optional Cortex LLM task).

with source as (

    select * from {{ source('raw', 'call_center_notes') }}

),

renamed as (

    select
        note_id,
        member_id,
        call_date,
        agent_id,
        upper(call_reason)                       as call_reason,
        call_duration_minutes,
        notes,

        -- derived columns
        (call_duration_minutes >= 30)            as is_long_call,
        length(notes)                            as note_length

    from source

)

select * from renamed
