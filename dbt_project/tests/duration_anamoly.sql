select * from {{ ref('fact_rides') }}
where trip_duration_minutes > 600 or trip_duration_minutes < 0
