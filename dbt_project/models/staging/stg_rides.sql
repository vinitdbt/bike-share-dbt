{{ config(
    materialized='view',
    schema='staging'
) }}

with source as (
    select *
    from {{ source('raw', 'raw_rides') }}
),

renamed as (

    select
        cast("Bike ID" as integer) as bike_id,
        cast("Start Station ID" as integer) as start_station_id,
        cast("End Station ID" as integer) as end_station_id,

        "Start Station Name" as start_station_name,
        "End Station Name" as end_station_name,

        cast("Start Station Latitude" as double) as start_station_latitude,
        cast("Start Station Longitude" as double) as start_station_longitude,
        cast("End Station Latitude" as double) as end_station_latitude,
        cast("End Station Longitude" as double) as end_station_longitude,

        "Start Time" as start_time,
        "Stop Time"  as stop_time,

        cast("Trip Duration" as integer) as trip_duration_seconds,
        cast("Trip_Duration_in_min" as integer) as trip_duration_min_raw,
        round("Trip Duration" / 60.0, 0) as trip_duration_min_calc,

        "User Type" as user_type,
        cast("Birth Year" as integer) as birth_year,
        cast("Gender" as integer) as gender_code,

        extract(year from "Start Time") as ride_year,
        extract(month from "Start Time") as ride_month,
        extract(day from "Start Time") as ride_day,
        extract(hour from "Start Time") as ride_hour,

        current_timestamp as loaded_at

    from source
)

select * from renamed
