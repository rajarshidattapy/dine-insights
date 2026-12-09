select
    order_date,
    restaurant_city,
    count(*) as order_count,
    sum(sales_amount) as sales_amount
from {{ source('raw', 'orders') }}
group by order_date, restaurant_city
