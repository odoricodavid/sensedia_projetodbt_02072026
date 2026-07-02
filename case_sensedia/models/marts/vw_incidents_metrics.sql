with fact as (
    select * from {{ ref('fact_incidents') }}
)

select
    cast(created_at as date) as data_referencia,
    complexity as complexidade,
    count(incident_sk) as total_incidentes,
    -- % SLA Atingido
    round(
        count(case when sla_status = 'Atingido' then 1 end) * 100.0 / count(incident_sk), 
        2
    ) as pct_sla_atingido,
    -- TTR Médio
    round(avg(ttr_minutes), 2) as ttr_medio_minutos
from fact
group by 
    created_at,
    complexity
order by 
    created_at desc,
    complexity asc