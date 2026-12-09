{% snapshot zomato_snapshot %}
{{
  config(
    unique_key='id',
    strategy='check',
    check_cols=['name', 'city', 'rating', 'rating_count', 'cost', 'cuisine']
  )
}}

select * from {{ source('raw', 'restaurant') }}

{% endsnapshot %}
