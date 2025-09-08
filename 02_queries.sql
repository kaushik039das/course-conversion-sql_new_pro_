-- 02_queries.sql
-- Key business questions and reusable queries for free-to-paid conversion analysis.
USE db_course_conversions;

-- 0) Quick sanity checks
-- How many students do we have? How many engagements? How many purchases?
SELECT COUNT(*) AS students FROM student_info;
SELECT COUNT(*) AS engagement_events FROM student_engagement;
SELECT COUNT(DISTINCT student_id) AS purchasers, COUNT(*) AS purchase_events FROM student_purchases;

-- 1) Overall free-to-paid conversion rate (lifetime)
-- Definition: % of registered students who ever made a purchase.
WITH purchasers AS (
  SELECT DISTINCT student_id FROM student_purchases
)
SELECT
  (SELECT COUNT(*) FROM student_info) AS total_registered_students,
  (SELECT COUNT(*) FROM purchasers) AS total_purchasers,
  ROUND((SELECT COUNT(*) FROM purchasers) / (SELECT COUNT(*) FROM student_info) * 100, 2) AS conversion_rate_pct;

-- 2) Conversion rate among engaged users
-- Definition: % of students who engaged at least once and later purchased.
WITH engaged AS (
  SELECT DISTINCT student_id FROM student_engagement
),
purchasers AS (
  SELECT DISTINCT student_id FROM student_purchases
)
SELECT
  (SELECT COUNT(*) FROM engaged) AS engaged_users,
  (SELECT COUNT(*) FROM engaged e JOIN purchasers p USING(student_id)) AS engaged_who_purchased,
  ROUND((SELECT COUNT(*) FROM engaged e JOIN purchasers p USING(student_id)) / (SELECT COUNT(*) FROM engaged) * 100, 2) AS engaged_conversion_rate_pct;

-- 3) Time-windowed conversion after registration (7/30/90 days)
WITH first_purchase AS (
  SELECT student_id, MIN(date_purchased) AS fp FROM student_purchases GROUP BY student_id
)
SELECT
  DATE_FORMAT(si.date_registered, '%Y-%m-01') AS cohort_month,
  COUNT(*) AS cohort_size,
  SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 7 THEN 1 ELSE 0 END) AS conv_7d,
  SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 30 THEN 1 ELSE 0 END) AS conv_30d,
  SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 90 THEN 1 ELSE 0 END) AS conv_90d,
  ROUND(SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 7 THEN 1 ELSE 0 END)/COUNT(*)*100,2) AS conv_7d_pct,
  ROUND(SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 30 THEN 1 ELSE 0 END)/COUNT(*)*100,2) AS conv_30d_pct,
  ROUND(SUM(CASE WHEN fp.fp IS NOT NULL AND DATEDIFF(fp.fp, si.date_registered) BETWEEN 0 AND 90 THEN 1 ELSE 0 END)/COUNT(*)*100,2) AS conv_90d_pct
FROM student_info si
LEFT JOIN first_purchase fp ON fp.student_id = si.student_id
GROUP BY 1
ORDER BY 1;

-- 4) Engagement-to-purchase funnel (engaged before purchasing)
WITH first_engagement AS (
  SELECT student_id, MIN(date_watched) AS fe FROM student_engagement GROUP BY student_id
),
first_purchase AS (
  SELECT student_id, MIN(date_purchased) AS fp FROM student_purchases GROUP BY student_id
)
SELECT
  COUNT(DISTINCT si.student_id) AS registered,
  COUNT(DISTINCT fe.student_id) AS engaged,
  COUNT(DISTINCT CASE WHEN fp.fp IS NOT NULL THEN fp.student_id END) AS purchasers,
  COUNT(DISTINCT CASE WHEN fp.fp IS NOT NULL AND fe.fe IS NOT NULL AND fp.fp >= fe.fe THEN fp.student_id END) AS engaged_then_purchased,
  ROUND(COUNT(DISTINCT CASE WHEN fp.fp IS NOT NULL THEN fp.student_id END)/COUNT(DISTINCT si.student_id)*100,2) AS reg_to_paid_pct,
  ROUND(COUNT(DISTINCT CASE WHEN fp.fp IS NOT NULL AND fe.fe IS NOT NULL AND fp.fp >= fe.fe THEN fp.student_id END)/COUNT(DISTINCT fe.student_id)*100,2) AS engaged_to_paid_pct
FROM student_info si
LEFT JOIN first_engagement fe ON fe.student_id = si.student_id
LEFT JOIN first_purchase fp ON fp.student_id = si.student_id;

-- 5) Time-to-convert distribution (days from engagement/registration to first purchase)
WITH first_purchase AS (
  SELECT student_id, MIN(date_purchased) AS fp FROM student_purchases GROUP BY student_id
),
first_engagement AS (
  SELECT student_id, MIN(date_watched) AS fe FROM student_engagement GROUP BY student_id
)
SELECT
  CASE
    WHEN DATEDIFF(fp.fp, COALESCE(fe.fe, si.date_registered)) < 0 THEN 'Negative (data_issue)'
    WHEN DATEDIFF(fp.fp, COALESCE(fe.fe, si.date_registered)) <= 7 THEN '0-7d'
    WHEN DATEDIFF(fp.fp, COALESCE(fe.fe, si.date_registered)) <= 30 THEN '8-30d'
    WHEN DATEDIFF(fp.fp, COALESCE(fe.fe, si.date_registered)) <= 90 THEN '31-90d'
    WHEN DATEDIFF(fp.fp, COALESCE(fe.fe, si.date_registered)) <= 180 THEN '91-180d'
    ELSE '180d+'
  END AS bucket,
  COUNT(*) AS purchasers
FROM student_info si
JOIN first_purchase fp ON fp.student_id = si.student_id
LEFT JOIN first_engagement fe ON fe.student_id = si.student_id
GROUP BY 1
ORDER BY FIELD(bucket,'Negative (data_issue)','0-7d','8-30d','31-90d','91-180d','180d+');

-- 6) Monthly KPI table (registered, engaged, purchasers, conversion rate)
WITH by_month AS (
  SELECT DATE_FORMAT(date_registered, '%Y-%m-01') AS ym, COUNT(*) AS registered FROM student_info GROUP BY 1
),
engaged AS (
  SELECT DATE_FORMAT(date_watched, '%Y-%m-01') AS ym, COUNT(DISTINCT student_id) AS engaged FROM student_engagement GROUP BY 1
),
purchasers AS (
  SELECT DATE_FORMAT(date_purchased, '%Y-%m-01') AS ym, COUNT(DISTINCT student_id) AS purchasers FROM student_purchases GROUP BY 1
)
SELECT
  ym,
  COALESCE(bm.registered,0) AS registered,
  COALESCE(e.engaged,0) AS engaged,
  COALESCE(p.purchasers,0) AS purchasers,
  CASE WHEN COALESCE(bm.registered,0)=0 THEN NULL
       ELSE ROUND(COALESCE(p.purchasers,0)/bm.registered*100,2) END AS reg_to_paid_pct
FROM (SELECT DISTINCT ym FROM (
        SELECT ym FROM by_month
        UNION SELECT ym FROM engaged
        UNION SELECT ym FROM purchasers
      ) u) months
LEFT JOIN by_month bm USING (ym)
LEFT JOIN engaged e USING (ym)
LEFT JOIN purchasers p USING (ym)
ORDER BY ym;

-- 7) Data quality checks
-- a) Purchases before registration
SELECT sp.student_id, MIN(sp.date_purchased) AS first_purchase, si.date_registered
FROM student_purchases sp
JOIN student_info si ON si.student_id = sp.student_id
GROUP BY sp.student_id, si.date_registered
HAVING MIN(sp.date_purchased) < si.date_registered;

-- b) Engagement before registration (allowed if using pre-reg content? Flag for review)
SELECT se.student_id, MIN(se.date_watched) AS first_watch, si.date_registered
FROM student_engagement se
JOIN student_info si ON si.student_id = se.student_id
GROUP BY se.student_id, si.date_registered
HAVING MIN(se.date_watched) < si.date_registered;

-- c) Nulls
SELECT COUNT(*) AS null_reg_dates FROM student_info WHERE date_registered IS NULL;
SELECT COUNT(*) AS null_watch_dates FROM student_engagement WHERE date_watched IS NULL;
SELECT COUNT(*) AS null_purchase_dates FROM student_purchases WHERE date_purchased IS NULL;
