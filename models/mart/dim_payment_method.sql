select distinct payment_method
from {{ ref('silver_orders') }}
