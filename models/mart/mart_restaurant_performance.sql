select
    r.restaurant_id,
    r.name,
    r.city,
    sum(f.sales_amount) filter (where f.order_status = 'Delivered') as delivered_revenue,
    sum(f.sales_amount) as total_sales_amount,
    avg(f.customer_rating) as avg_customer_rating,
    avg(f.delivery_time_min) filter (where f.order_status = 'Delivered') as avg_delivery_time_min
from {{ ref('fact_orders') }} f
inner join {{ ref('dim_restaurant') }} r
    on f.restaurant_id = r.restaurant_id
group by r.restaurant_id, r.name, r.city
