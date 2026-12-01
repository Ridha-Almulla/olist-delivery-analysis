-- 06_review_score_checks: review columns used in the analysis
-- Goal: check the review columns that Q2 needs.
--   review_score: for the average score.
--   order_id: to join reviews to orders.
--   review_answer_timestamp: to pick the latest review.
--     (In PostgreSQL, NULLs come first with DESC, so a NULL here
--      would be picked as the "latest" review.)
-- Result: 99,224 rows. No missing score, order_id, or answer time.
--   Scores range from 1 to 5.
-- Decision: no cleaning needed.

SELECT COUNT(*) AS all_rows,
       COUNT(review_score) AS rows_with_score,
       COUNT(order_id) AS rows_with_order,
       COUNT(review_answer_timestamp) AS rows_with_answer_time,
       MIN(review_score) AS min_score,
       MAX(review_score) AS max_score
FROM order_reviews;
