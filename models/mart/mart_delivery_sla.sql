select
    f.date_key as order_date,
    r.city,
    f.order_hour,
    round(median(f.delivery_time_min), 2) as p50,
    round(quantile_cont(f.delivery_time_min, 0.9), 2) as p90
from {{ ref('fact_orders') }} f
inner join {{ ref('dim_restaurant') }} r
    on f.restaurant_id = r.restaurant_id
where f.order_status = 'Delivered'
group by 1, 2, 3
