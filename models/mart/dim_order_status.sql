select distinct order_status
from {{ ref('silver_orders') }}
