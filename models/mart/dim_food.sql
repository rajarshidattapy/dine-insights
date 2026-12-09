select
    f_id as food_id,
    item,
    is_veg
from {{ ref('silver_food') }}
