-- Q2: Do late orders get lower review scores?
-- Uses the latest review per order (ROW_NUMBER ... DESC, rn = 1).
-- Delay = delivered date - estimated date, in days (same as Q1).
-- Result (orders / avg score):
--   early        88,163 / 4.29
--   on_time       1,280 / 4.03
--   late_1_3      1,852 / 3.29
--   late_4_7      1,748 / 2.10
--   late_8_plus   2,781 / 1.70
-- Check: groups sum to 95,824 = 96,470 delivered minus 646 with no review.
--   No fan-out.
-- Finding: the score drops as delay grows. The biggest drop is
--   between on time and 1-3 days late.
-- On-time score (4.03) is close to early (4.29). This supports
--   measuring delay by day, not by timestamp.
-- Note: this shows a link, not proof that delay causes low scores.

with delivered as(

  select order_delivered_customer_date:: date - order_estimated_delivery_date::date as delay_days
  , order_id
  from orders
  where order_status='delivered' AND order_delivered_customer_date is not null
),
 ranked_reviews as (
select order_id, review_score,
Row_Number () Over (partition by order_id order by review_answer_timestamp Desc) as rn
from order_reviews
)
SELECT CASE WHEN d.delay_days < 0  THEN 'early'
            WHEN d.delay_days = 0  THEN 'on_time'
            WHEN d.delay_days <= 3 THEN 'late_1_3'
            WHEN d.delay_days <= 7 THEN 'late_4_7'
            ELSE 'late_8_plus' END AS delay_group,
            count(*) as orders, ROUND(AVG(r.review_score), 2) AS avg_score
FROM delivered d
JOIN ranked_reviews r ON r.order_id = d.order_id
where rn=1
group by delay_group
order by Min(d.delay_days);
