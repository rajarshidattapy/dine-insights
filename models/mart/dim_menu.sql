select
    menu_id,
    try_cast(r_id as bigint) as restaurant_id,
    f_id as food_id,
    cuisine,
    price_value,
    price_is_for_two
from {{ ref('silver_menu') }}
