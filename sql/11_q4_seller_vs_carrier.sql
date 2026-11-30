-- Q4: In late orders, was the seller late to hand the order to the carrier?
-- Seller late = carrier date is on a later day than the shipping limit date.
-- Shipping limit per order = MAX of its items.
--   Decision: call the seller late only with clear evidence.
-- Excluded: missing carrier date, or carrier date after customer delivery
--   (data errors found in file 03).
-- Result: 6,533 late orders. Seller late in 1,460 = 22.35%.
-- Sensitivity: by exact time, seller late = 1,814 = 27.77%.
-- Decision: use days. Handing over a few hours late on the same day
--   usually does not delay shipping. Same logic as Q1.
-- Finding: in about 78% of late orders the seller was on time.
--   The delay happened after the handover (carrier, or a tight promise).
-- Check: 6,533 = 6,534 from Q1 minus 1 excluded order.
--   The CTE has one row per order, so no fan-out.

with order_limit as(
select order_id, max(shipping_limit_date) as limit_date
from order_items
group by order_id
)
select count(*) as late_orders,
sum(case when o.order_delivered_carrier_date::date> l.limit_date::date Then 1 else 0 end) as seller_late,
round (100.0 * sum(case when o.order_delivered_carrier_date::date> l.limit_date::date Then 1 else 0 end)/count(*),2) as seller_late_pct
from orders o join order_limit l on o.order_id= l.order_id
where order_delivered_customer_date::date> order_estimated_delivery_date::date and
order_status='delivered' and order_delivered_customer_date is not null and order_delivered_carrier_date is not null 
and order_delivered_customer_date>= order_delivered_carrier_date;
