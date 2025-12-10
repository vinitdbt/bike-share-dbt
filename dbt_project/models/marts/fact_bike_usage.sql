{{ config(
    materialized='table',
    schema='marts'
) }}

with base as (
    select *
    from {{ ref('fact_rides') }}
)

select
    bike_id,
    count(*) as total_trips,
    avg(trip_duration_minutes) as avg_trip_duration
from base
group by bike_id
order by total_trips desc
