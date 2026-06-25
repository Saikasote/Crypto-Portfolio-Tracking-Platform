{{ config(
    materialized='table'
) }}

with user_transactions as (
    select * from {{ ref('stg_user_transactions') }}
),

market_prices as (
    select * from {{ ref('stg_market_prices') }}
),

user_assets as (
    select distinct
        user_id,
        asset_ticker
    from user_transactions
),

timeline_grid as (
    select 
        p.price_date,
        ua.user_id,
        ua.asset_ticker,
        p.close_price
    from market_prices p
    cross join user_assets ua on p.asset_ticker = ua.asset_ticker
),

running_balances as (
    select 
        tg.price_date,
        tg.user_id,
        tg.asset_ticker,
        tg.close_price,
        coalesce(
            sum(ut.net_quantity) over (
                partition by tg.user_id, tg.asset_ticker 
                order by tg.price_date 
                rows between unbounded preceding and current row
            ), 
            0.0
        ) as current_holding_quantity
    from timeline_grid tg
    left join user_transactions ut 
        on tg.user_id = ut.user_id 
        and tg.asset_ticker = ut.asset_ticker 
        and tg.price_date = ut.transaction_date
),

final_calculations as (
    select
        price_date,
        user_id,
        asset_ticker,
        current_holding_quantity,
        close_price as asset_price_usd,
        round(current_holding_quantity * close_price, 2) as current_valuation_usd
    from running_balances
)

select * from final_calculations
where current_holding_quantity > 0
order by user_id, price_date desc, asset_ticker