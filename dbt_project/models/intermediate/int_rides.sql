{{ config(
    materialized='view',
    schema='intermediate'
) }}

with base as (

    select *
    from {{ ref('stg_rides') }}

),

enriched as (

    select
        -- identifiers
        bike_id,
        start_station_id,
        end_station_id,

        start_station_name,
        end_station_name,

        start_station_latitude,
        start_station_longitude,
        end_station_latitude,
        end_station_longitude,

        start_time,
        stop_time,

        -- durations
        trip_duration_seconds,
        trip_duration_min_raw,

        -- compute duration from timestamps
        datediff('second', start_time, stop_time) as trip_duration_seconds_calc,
        (datediff('second', start_time, stop_time) / 60.0) as trip_duration_minutes_calc,

        -- duration quality flag
        case
            when abs(trip_duration_seconds - datediff('second', start_time, stop_time)) < 60
                then 'matching'
            when trip_duration_seconds > datediff('second', start_time, stop_time)
                then 'raw_greater'
            when trip_duration_seconds < datediff('second', start_time, stop_time)
                then 'raw_smaller'
            else 'unknown'
        end as duration_comparison_status,

        -- user info
        user_type,
        birth_year,
        gender_code,

        -- gender label
        case gender_code
            when 1 then 'Male'
            when 2 then 'Female'
            else 'Unknown'
        end as gender,

        -- age
        extract(year from current_date) - birth_year as age,

        -- age buckets
        case
            when extract(year from current_date) - birth_year < 18 then 'Under 18'
            when extract(year from current_date) - birth_year between 18 and 25 then '18-25'
            when extract(year from current_date) - birth_year between 26 and 40 then '26-40'
            when extract(year from current_date) - birth_year between 41 and 60 then '41-60'
            else '60+'
        end as age_group,

        -- enrich with date parts
        extract(dow from start_time) as day_of_week,
        extract(hour from start_time) as hour_of_day,

        case
            when extract(hour from start_time) between 6 and 10 then 'Morning Peak'
            when extract(hour from start_time) between 17 and 20 then 'Evening Peak'
            when extract(hour from start_time) between 21 and 23 then 'Late Night'
            else 'Off Peak'
        end as ride_period,

        case when start_station_id = end_station_id
            then 'Round Trip'
            else 'One Way'
        end as trip_category,

        ride_year,
        ride_month,
        ride_day,
        ride_hour,

        loaded_at

    from base
)

select *
from enriched
