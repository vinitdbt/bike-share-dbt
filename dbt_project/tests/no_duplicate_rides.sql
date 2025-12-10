select ride_id, count(*) from {{ ref('fact_rides') }} 
group by ride_id
having count(*) > 1
