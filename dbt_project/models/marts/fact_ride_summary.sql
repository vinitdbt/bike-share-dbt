{{ config(
    materialized='table',
    schema='marts'
) }}

with base as (
    select *
    from {{ ref('fact_rides') }}
)

select
    date(start_time) as ride_date,
    user_type,
    gender,
    count(*) as total_rides,
    avg(trip_duration_minutes) as avg_trip_duration,
    min(trip_duration_minutes) as min_trip_duration,
    max(trip_duration_minutes) as max_trip_duration
from base
group by 1, 2, 3
order by ride_date
