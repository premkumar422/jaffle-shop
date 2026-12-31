with

order_items as (

    select * from {{ ref('stg_order_items') }}

),


orders as (

    select * from {{ ref('stg_orders') }}

),

products as (

    select * from {{ ref('stg_products') }}

),

supplies as (

    select * from {{ ref('stg_supplies') }}

),

order_supplies_summary as (

    select
        product_id,

        sum(supply_cost) as supply_cost,
        sum(
            case
                when is_perishable_supply then supply_cost
                else 0
            end
        ) as supply_cost_perishable,
        sum(
            case
                when not is_perishable_supply then supply_cost
                else 0
            end
        ) as supply_cost_nonperishable,
        (
            count(*) > 0
            and count(supply_cost) = count(*)
            and count(is_perishable_supply) = count(*)
        ) as has_complete_supply_classification

    from supplies

    group by 1

),

joined as (

    select
        order_items.*,

        orders.ordered_at,

        products.product_name,
        products.product_price,
        products.is_food_item,
        products.is_drink_item,

        order_supplies_summary.supply_cost,
        case
            when order_supplies_summary.has_complete_supply_classification
                then order_supplies_summary.supply_cost_perishable
            else null
        end as supply_cost_perishable,
        case
            when order_supplies_summary.has_complete_supply_classification
                then order_supplies_summary.supply_cost_nonperishable
            else null
        end as supply_cost_nonperishable

    from order_items

    left join orders on order_items.order_id = orders.order_id

    left join products on order_items.product_id = products.product_id

    left join order_supplies_summary
        on order_items.product_id = order_supplies_summary.product_id

)

select * from joined
