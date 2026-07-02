-- Modelo incrimental

{{
    config(
        materialized='incremental',
        unique_key='incident_sk'
    )
}}

with incidents as (
    select * from {{ ref('int_incidents') }}
    -- Filtro de primeira execução: pega todos os registros (Primera execução dará is_incremental() = false ) 
    -- Nas cargas seguintes, pega apenas registros novos ou atualizados.
    {% if is_incremental() %}
        where created_at > (select max(created_at) from {{ this }})
    {% endif %}

)

select
    -- Criando a Surrogate Key (ID único) a partir do ticket_id
    md5(cast(ticket_id as string)) as incident_sk,
    ticket_id,
    organization_id,
    tenant_id,
    business_unit,
    created_at,
    restored_at,
    group_name,
    offender_group,
    complexity,
    ttr_minutes,
    sla_status,
    -- No mart, transformamos o booleano em rótulo humano conforme boa prática
    case when is_post_mortem then 'Sim' else 'Não' end as post_mortem_label
from incidents