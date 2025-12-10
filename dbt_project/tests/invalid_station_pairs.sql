select * from {{ ref('fact_rides') }}
where start_station_key is null
   or end_station_key is null
