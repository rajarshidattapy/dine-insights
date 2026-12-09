select
    f.date_key,
    r.city,
    count(*) as order_count,
    count(*) filter (where f.order_status = 'Delivered') as delivered_count,
    count(*) filter (where f.order_status = 'Cancelled') as cancelled_count,
    count(*) filter (where f.order_status = 'Cancelled')::double
        / nullif(count(*), 0) as cancel_rate,
    sum(f.sales_amount) filter (where f.order_status = 'Delivered') as gmv,
    sum(f.sales_amount) filter (where f.order_status = 'Delivered')::double
        / nullif(count(*) filter (where f.order_status = 'Delivered'), 0) as aov
from {{ ref('fact_orders') }} f
inner join {{ ref('dim_restaurant') }} r
    on f.restaurant_id = r.restaurant_id
group by f.date_key, r.city
