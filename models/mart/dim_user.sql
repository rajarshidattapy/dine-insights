select
    user_id,
    name,
    age,
    gender,
    marital_status,
    occupation,
    monthly_income_min,
    monthly_income_max,
    educational_qualifications,
    family_size
from {{ ref('silver_users') }}
