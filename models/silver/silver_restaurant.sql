select
    idx,
    id as restaurant_id,
    name,
    city,
    rating as rating_raw,
    try_cast(nullif(rating, '--') as double) as rating,
    rating_count as rating_count_raw,
    try_cast(regexp_extract(rating_count, '([0-9]+)K?', 1) as bigint)
        * case when rating_count like '%K%' then 1000 else 1 end as rating_count,
    rating_count like '%+%' as rating_count_approximate,
    cost as cost_raw,
    try_cast(replace(replace(cost, '₹', ''), ',', '') as bigint) as cost,
    cuisine,
    lic_no,
    nullif(lic_no, 'license') as license_id,
    link,
    address,
    menu
from {{ source('raw', 'restaurant') }}
