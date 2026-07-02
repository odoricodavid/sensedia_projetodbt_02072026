with source as (
    select * from {{ ref('raw_tickets') }}
),

dedup as (
    select
        *,
        row_number() over (
            partition by ticket_id 
            order by snapshot_at desc
        ) as rn
    from source
)

select
    ticket_id,
    cast(snapshot_at as timestamp) as snapshot_at,
    cast(created_at as timestamp) as created_at,
    status,
    priority,
    group_name,
    organization_id,
    string_split(tags, '|') as tags_list -- Transforma "incident|prod" em lista
from dedup
where rn = 1