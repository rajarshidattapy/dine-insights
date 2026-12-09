select
    try_cast(idx as bigint) as idx,
    menu_id,
    try_cast(r_id as bigint) as r_id,
    f_id,
    cuisine,
    price,
    try_cast(regexp_extract(price, '[0-9]+[.]?[0-9]*') as double) as price_value,
    price like '%FOR TWO%' as price_is_for_two
from {{ source('raw', 'menu') }}
