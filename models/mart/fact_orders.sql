select
    order_id,
    order_date as date_key,
    hour(order_timestamp) as order_hour,
    user_id,
    r_id as restaurant_id,
    payment_method,
    order_status,
    items_count,
    sales_qty,
    subtotal,
    discount,
    delivery_fee,
    gst,
    sales_amount,
    customer_rating,
    delivery_time_min
from {{ ref('silver_orders') }}
