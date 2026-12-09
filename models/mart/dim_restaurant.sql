select
    restaurant_id,
    name,
    city,
    rating,
    rating_count,
    rating_count_approximate,
    cost,
    cuisine,
    license_id,
    address,
    link
from {{ ref('silver_restaurant') }}
