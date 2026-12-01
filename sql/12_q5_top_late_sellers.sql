-- Q5: Which sellers cause the most seller-late orders?
--   Is the problem in a few sellers or spread across many?
-- Seller late = same definition as Q4 (by day, MAX limit per order and seller,
--   impossible carrier dates excluded).
-- Result: 515 sellers have at least one seller-late order.
--   Top seller: 66 orders = 4.52%.
--   Top 10 sellers = 20.05% of seller-late orders (about 2% of these sellers).
-- Check: total = 1,461 = 1,460 from Q4 + 1 order that had two late sellers.
--   An order with two late sellers counts once for each seller.
-- Finding: some concentration. Following up the top 10 sellers is easy and useful.
--   But 80% is spread across 505 sellers, and seller delay is only 22% of
--   late orders (Q4). So the top 10 explain only about 4.5% of all late orders.
--   Fixing sellers alone will not fix most delays.

with seller_orders as (
  select seller_id, order_id, max(shipping_limit_date) as limit_date
  from order_items
  group by order_id , seller_id
),
seller_late as (
select s.seller_id, count(*) as late_orders
from seller_orders s join orders o on s.order_id =o.order_id
where order_status='delivered'
 and order_delivered_customer_date:: date> order_estimated_delivery_date::date
 and order_delivered_carrier_date::date> limit_date::date
 and order_delivered_customer_date is not null
 and order_delivered_carrier_date is not null
 and order_delivered_customer_date >= order_delivered_carrier_date
group by seller_id
)
select seller_id, late_orders, round(100.0* late_orders/sum(late_orders) over(),2) as share_pct,
round(100.0* sum(late_orders) over(order by late_orders desc,seller_id)/sum(late_orders) over(),2) as cumulative_pct
from seller_late
order by late_orders desc,seller_id
limit 10;

