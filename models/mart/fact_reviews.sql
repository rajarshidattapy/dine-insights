select
    review_id,
    order_id,
    user_id,
    restaurant_id,
    review_date as date_key,
    rating,
    comment
from {{ ref('silver_reviews') }}
