{{ config(
    materialized = 'table',
    schema='marts'
) }}

with rides as (
    select
        -- Generate a unique ride_id using bike_id, start_time, stop_time, and user_type
        {{ dbt_utils.generate_surrogate_key(['bike_id', 'start_time', 'stop_time', 'user_type']) }} as ride_id,
        *
    from {{ ref('int_rides') }}
),

users as (
    select
        user_id,
        user_type,
        birth_year,
        gender_code
    from {{ ref('dim_users') }}
),

stations as (
    select
        station_id,
        station_name,
        latitude,
        longitude
    from {{ ref('dim_stations') }}
),

joined as (
    select
        -- Ride info
        r.ride_id,
        r.bike_id, 
        r.start_time,
        r.stop_time,
        r.trip_duration_seconds,
        r.trip_duration_minutes_calc as trip_duration_minutes,

        -- User info
        r.user_type,
        r.gender_code,
        r.gender,
        r.birth_year,
        u.user_id,

        -- Start station info
        r.start_station_id,
        s1.station_id as start_station_key,
        r.start_station_name,
        r.start_station_latitude,
        r.start_station_longitude,

        -- End station info
        r.end_station_id,
        s2.station_id as end_station_key,
        r.end_station_name,
        r.end_station_latitude,
        r.end_station_longitude

    from rides r

    left join users u
        on r.user_type = u.user_type
        and r.gender_code = u.gender_code
        and r.birth_year = u.birth_year

    left join stations s1
        on r.start_station_id = s1.station_id

    left join stations s2
        on r.end_station_id = s2.station_id
)

select *
from joined
