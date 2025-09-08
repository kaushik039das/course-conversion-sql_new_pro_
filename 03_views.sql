-- 03_views.sql
USE db_course_conversions;

-- First purchase per student
CREATE OR REPLACE VIEW v_first_purchase AS
SELECT
  sp.student_id,
  MIN(sp.date_purchased) AS first_purchase_date
FROM student_purchases sp
GROUP BY sp.student_id;

-- First engagement per student
CREATE OR REPLACE VIEW v_first_engagement AS
SELECT
  se.student_id,
  MIN(se.date_watched) AS first_engagement_date
FROM student_engagement se
GROUP BY se.student_id;

-- Registration cohort (month)
CREATE OR REPLACE VIEW v_registration_cohort AS
SELECT
  si.student_id,
  si.date_registered,
  DATE_FORMAT(si.date_registered, '%Y-%m-01') AS cohort_month
FROM student_info si;

-- Analysis base table (one row per student)
CREATE OR REPLACE VIEW v_student_base AS
SELECT
  c.student_id,
  c.date_registered,
  c.cohort_month,
  fe.first_engagement_date,
  fp.first_purchase_date,
  DATEDIFF(fp.first_purchase_date, COALESCE(fe.first_engagement_date, c.date_registered)) AS days_to_convert
FROM v_registration_cohort c
LEFT JOIN v_first_engagement fe USING (student_id)
LEFT JOIN v_first_purchase fp USING (student_id);
