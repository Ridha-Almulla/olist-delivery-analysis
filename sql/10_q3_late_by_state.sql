-- Q3: Which states have the highest late rate?
--   And is it a short promise or a slow delivery?
-- Promised days = estimated date - purchase date.
-- Actual days   = delivered date - purchase date. Both in days.
-- Only states with 100+ delivered orders (24 of 27 states).
-- Result (orders / promised / actual / late %):
--   AL      397 / 33.21 / 24.50 / 21.41
--   MA      717 / 31.08 / 21.51 / 17.43
--   SE      335 / 31.48 / 21.46 / 15.22
--   SP   40,494 / 19.78 /  8.70 /  4.49
-- Check: SP has the most orders (about 42% of all delivered). Expected.
-- Finding: AL is late almost 5 times more often than SP.
--   The top late states get LONGER promises, but delivery is
--   much slower. So the problem is slow delivery, not a short promise.
-- Note: average actual days is below promised days in every state.
--   The average hides a few very late orders. That is why late % matters.

Select
C.customer_state as state, Count(*) as orders,
 Round( AVG( order_estimated_delivery_date::date-o.order_purchase_timestamp::date),2) as avg_promised_days,
 Round(AVG(order_delivered_customer_date::date- order_purchase_timestamp::date),2) as avg_actual_days,

Round(100.0* Sum(Case When order_delivered_customer_date::date> order_estimated_delivery_date::date Then 1 Else 0 End)
/Count(*),2) as late_pct
From
customers C join orders O on C.customer_id = O.customer_id
where order_status='delivered' And order_delivered_customer_date is not null
group by C.customer_state
Having Count(*)>=100
Order by late_pct desc;

