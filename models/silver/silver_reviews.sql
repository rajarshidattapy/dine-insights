select
    review_id,
    order_id,
    user_id,
    restaurant_id,
    rating,
    comment,
    review_date
from {{ source('raw', 'reviews') }}
