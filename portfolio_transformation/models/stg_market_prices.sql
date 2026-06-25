{{ config(materialized='view') }}

with raw_prices as (
    select * from {{ source('databricks_bronze', 'bronze_market_prices') }}
)

select
    price_date,
    asset_ticker,
    coalesce(close_price, 0.0) as close_price,
    current_timestamp() as processed_at
from raw_prices
where price_date is not null