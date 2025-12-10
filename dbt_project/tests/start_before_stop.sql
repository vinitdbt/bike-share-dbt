select * from {{ ref('fact_rides') }}
where start_time > stop_time
