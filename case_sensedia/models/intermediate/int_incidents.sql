with tickets as (
    select * from {{ ref('stg_tickets') }}
    -- Regra: Apenas tickets com tag incident, excluindo testes e duplicados
    where list_contains(tags_list, 'incident')
      and not list_contains(tags_list, 'duplicate')
      and not list_contains(tags_list, 'test')
),

history as (
    -- Aqui usamos direto o ref do seed por enquanto para simplificar
    select distinct * from {{ ref('raw_ticket_history') }}
),

orgs as (
    select * from {{ ref('raw_org_tenant') }}
),

joined as (
    select
        t.ticket_id,
        t.organization_id,
        o.tenant_id,
        o.business_unit,
        t.created_at,
        cast(h.restored_at as timestamp) as restored_at,
        t.group_name,
        
        -- Regra de Offender: Pega o que vem antes de __ (ex: cliente__backend -> cliente)
        split_part(h.offender, '__', 1) as offender_group,
        
        -- Regra de Complexidade (Mapa Grupo -> Complexidade + Fallback no histórico)
        case 
            when t.group_name = 'CSP-N1' then 'N1'
            when t.group_name = 'CSP-N2-CORE' then 'N2'
            when t.group_name in ('SRE', 'Security') then 'N3'
            else coalesce(h.complexity, 'N/A')
        end as complexity,

        -- TTR em minutos
        date_diff('minute', t.created_at, cast(h.restored_at as timestamp)) as ttr_minutes,

        -- Trata post_mortem como booleano
        cast(case when lower(cast(h.post_mortem as string)) in ('1', 'true', 'sim') then 1 else 0 end as boolean) as is_post_mortem,
        
        h.sla_status as history_sla_status

    from tickets t
    left join history h on t.ticket_id = h.ticket_id
    left join orgs o on t.organization_id = o.organization_id
),

final_rules as (
    select
        *,
        -- Regra de SLA: Atingido se TTR <= 60 min, senão Violado. Fallback no histórico.
        case 
            when ttr_minutes <= 60 then 'Atingido'
            when ttr_minutes > 60 then 'Violado'
            when restored_at is null then 'Em Andamento'
            else coalesce(history_sla_status, 'Desconhecido')
        end as sla_status
    from joined
)

select * from final_rules