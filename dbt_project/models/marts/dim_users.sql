{{ config(
    materialized='table',
    schema='marts'
) }}

with base as (
    select
        user_type,
        birth_year,
        gender_code,
        gender,

     
        {{ compute_age('birth_year') }} as age,

        age_group
    from {{ ref('int_rides') }}
),

dedup_users as (

    select distinct
        {{ dbt_utils.generate_surrogate_key([
    'bike_id', 
    'start_time', 
    'stop_time',
    'start_station_id',
    'end_station_id',
    'user_type'
]) }} as ride_id
,

        user_type,
        birth_year,
        gender_code,
        gender,
        age,
        age_group

    from base
)

select *
from dedup_users
order by user_id
