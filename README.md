# Calculating Free-to-Paid Conversion Rate with SQL (MySQL)

A clean, resume-ready SQL analytics project that measures **free-to-paid conversion** for an online course platform.
It uses three tables:

- `student_info(student_id, date_registered)` — registration events
- `student_engagement(student_id, date_watched)` — free content engagement
- `student_purchases(purchase_id, student_id, date_purchased)` — paid conversions

> ✅ This repo contains polished SQL, cohort analysis, time-windowed conversions, a funnel, KPIs, and data quality checks.

---

## How to Run (MySQL 8+)

1. Create DB and load sample data (from the provided dump):
   ```sql
   SOURCE data/00_raw_dump.sql;
   ```

2. (Optional) Recreate minimal schema from scratch:
   ```sql
   SOURCE sql/01_schema.sql;
   ```

3. Create analysis views and run queries:
   ```sql
   SOURCE sql/03_views.sql;
   SOURCE sql/02_queries.sql;
   ```

---

## What You'll Get

### 1) Overall Conversion
- **Definition:** % of registered users who ever purchase.
- Query: `02_queries.sql` section **(1)**

### 2) Conversion Among Engaged Users
- **Definition:** % of users who engaged at least once and purchased.
- Query: `02_queries.sql` section **(2)**

### 3) Cohort Conversion (7/30/90 days)
- Track conversion by **registration cohort (YYYY-MM)** and within 7/30/90 days.
- Query: `02_queries.sql` section **(3)**

### 4) Engagement → Purchase Funnel
- Registered → Engaged → Purchased → **Engaged then Purchased**.
- Query: `02_queries.sql` section **(4)**

### 5) Time to Convert
- Buckets from engagement/registration to first purchase.
- Query: `02_queries.sql` section **(5)**

### 6) Monthly KPIs
- Registered, Engaged (distinct), Purchasers (distinct), **Reg→Paid %**.
- Query: `02_queries.sql` section **(6)**

### 7) Data Quality Checks
- Purchases/Engagement before registration; null dates.
- Query: `02_queries.sql` section **(7)**

---

## Assumptions & Notes (Documented)

- **Free users** are defined as registered users (appear in `student_info`).  
- **Engagement** is optional and may occur before/after registration (flagged by DQ checks).  
- **First purchase** per student is used to calculate time-to-convert and windows.  
- MySQL 8+ functions used: `DATE_FORMAT`, `DATEDIFF`, CTEs, `FIELD()`.  
- For analytics, views in `03_views.sql` standardize entities like first engagement/purchase.

---

## Quick ER Sketch

```
student_info (student_id PK) ──< student_engagement (*, student_id)
student_info (student_id PK) ──< student_purchases (purchase_id PK, student_id)
```

---

## Resume-Ready Highlights (Paste into Resume)

- Built a **SQL analytics pipeline** in MySQL to measure **free→paid conversion** for a course platform.
- Implemented **cohort analysis (7/30/90-day windows)**, **engagement→purchase funnel**, and **time-to-convert** distributions.
- Authored **data quality checks** to detect temporal inconsistencies (purchases/engagement before registration).
- Delivered **clean, modular SQL** (schema, views, queries) and reproducible steps.

---

## Files

```
data/
  00_raw_dump.sql         # provided dataset (full dump)
sql/
  01_schema.sql           # minimal schema (rebuild)
  02_queries.sql          # analysis queries (KPIs, cohorts, funnel, DQ)
  03_views.sql            # reusable views (first engagement/purchase, cohorts)
README.md
```

---

## Extending the Project

- Add revenue info to `student_purchases` and compute **ARPPU**, **LTV**, **CAC payback**.
- Add course-level dimension tables to analyze **conversion by course/topic**.
- Integrate with BI (e.g., Power BI) via MySQL connector for dashboards.
