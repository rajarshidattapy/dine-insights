select
    order_date as date_key,
    year(order_date) as year,
    quarter(order_date) as quarter,
    month(order_date) as month,
    monthname(order_date) as month_name,
    day(order_date) as day,
    dayname(order_date) as day_name,
    dayofweek(order_date) as day_of_week
from (select distinct order_date from {{ ref('silver_orders') }})
