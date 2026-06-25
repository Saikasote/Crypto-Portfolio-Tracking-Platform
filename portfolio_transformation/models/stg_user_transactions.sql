{{ config(materialized='view') }}

with raw_transactions as (
    select * from {{ source('databricks_bronze', 'bronze_user_transactions') }}
)

select
    transaction_id,
    user_id,
    transaction_date,
    asset_ticker,
    upper(transaction_type) as transaction_type,
    quantity,
    case 
        when upper(transaction_type) = 'BUY' then quantity
        when upper(transaction_type) = 'SELL' then -quantity
        else 0.0
    end as net_quantity,
    current_timestamp() as processed_at
from raw_transactions