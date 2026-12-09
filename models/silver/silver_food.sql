select
    idx,
    f_id,
    item,
    veg_or_non_veg,
    case
        when veg_or_non_veg = 'Veg' then true
        when veg_or_non_veg = 'Non-veg' then false
        else null
    end as is_veg
from {{ source('raw', 'food') }}
