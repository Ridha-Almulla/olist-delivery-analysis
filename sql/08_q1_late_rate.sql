-- Q1: What percent of delivered orders arrived late?
-- Late = delivered on a day after the estimated delivery date.
-- Result: 96,470 delivered orders, 6,534 late = 6.77%.
-- Check: comparing full timestamps gives 8.11%, close to the ~8%
--   reported in public Olist analyses.
-- Why the difference: the estimated date has no time (00:00:00),
--   so an order delivered on the promised day counts as late by timestamp.
-- Decision: measure delay by day (::date). Delivered on the promised day = on time.

select count(*) as delivered_orders,
Sum(case when order_estimated_delivery_date::date< order_delivered_customer_date::date Then 1 Else 0 End) As late_orders,
Round(100.0* Sum(case when order_estimated_delivery_date::date< order_delivered_customer_date::date Then 1 Else 0 End) / Count(*),2 )  As late_pct,
Round(100.0* Sum(case when order_estimated_delivery_date< order_delivered_customer_date Then 1 Else 0 End) / Count(*),2 )  As late_pct_timestamp
from orders
where order_status='delivered' and order_delivered_customer_date is not null;
