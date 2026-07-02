-- Este teste falha se encontrar algum incidente onde o TTR seja negativo

select
    ticket_id,
    ttr_minutes
from {{ ref('fact_incidents') }}
where ttr_minutes < 0