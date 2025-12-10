{{ config(
    materialized='table',
    schema='marts'
) }}

with rides as (
    select
        start_station_id,
        start_station_name,
        start_station_latitude,
        start_station_longitude,
        end_station_id,
        end_station_name,
        end_station_latitude,
        end_station_longitude,
        start_time,
        stop_time
    from {{ ref('int_rides') }}
),

start_stations as (
    select
        start_station_id as station_id,
        start_station_name as station_name,
        start_station_latitude as latitude,
        start_station_longitude as longitude,
        min(start_time) as first_used_at,
        max(start_time) as last_used_at,
        count(*) as trips_started
    from rides
    group by 1,2,3,4
),

end_stations as (
    select
        end_station_id as station_id,
        end_station_name as station_name,
        end_station_latitude as latitude,
        end_station_longitude as longitude,
        min(stop_time) as first_used_at,
        max(stop_time) as last_used_at,
        count(*) as trips_ended
    from rides
    group by 1,2,3,4
),

combined as (
    select
        coalesce(s.station_id, e.station_id) as station_id,
        coalesce(s.station_name, e.station_name) as station_name,
        coalesce(s.latitude, e.latitude) as latitude,
        coalesce(s.longitude, e.longitude) as longitude,
        least(s.first_used_at, e.first_used_at) as first_used_at,
        greatest(s.last_used_at, e.last_used_at) as last_used_at,
        coalesce(s.trips_started, 0) as trips_started,
        coalesce(e.trips_ended, 0) as trips_ended,
        coalesce(s.trips_started, 0) + coalesce(e.trips_ended, 0) as total_trips,
        
        -- classifying station type
        case
            when s.station_id is not null and e.station_id is not null then 'Start & End'
            when s.station_id is not null then 'Start Only'
            when e.station_id is not null then 'End Only'
            else 'Unknown'
        end as station_type

    from start_stations s
    full outer join end_stations e
        on s.station_id = e.station_id
)

select * from combined
order by station_id
