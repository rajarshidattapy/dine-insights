select
    idx,
    user_id,
    name,
    email,
    password,
    "Age" as age,
    "Gender" as gender,
    "Marital Status" as marital_status,
    "Occupation" as occupation,
    "Monthly Income" as monthly_income,
    case "Monthly Income"
        when 'No Income' then 0
        when 'Below Rs.10000' then 0
        when '10001 to 25000' then 10001
        when '25001 to 50000' then 25001
        when 'More than 50000' then 50001
    end as monthly_income_min,
    case "Monthly Income"
        when 'No Income' then 0
        when 'Below Rs.10000' then 9999
        when '10001 to 25000' then 25000
        when '25001 to 50000' then 50000
    end as monthly_income_max,
    "Educational Qualifications" as educational_qualifications,
    "Family size" as family_size
from {{ source('raw', 'users') }}
