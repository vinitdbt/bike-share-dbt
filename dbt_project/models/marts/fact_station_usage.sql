{{ config(
    materialized='table',
    schema='marts'
) }}

with base as (
    select *
    from {{ ref('fact_rides') }}
)

select
    start_station_id,
    start_station_name,
    count(*) as trips_started
from base
group by 1, 2
union all
select
    end_station_id as station_id,
    end_station_name as station_name,
    count(*) as trips_ended
from base
group by 1, 2
