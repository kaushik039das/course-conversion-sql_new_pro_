-- 01_schema.sql
-- Minimal schema for db_course_conversions (MySQL 8+). Use the full dump in /data for sample data.
CREATE DATABASE IF NOT EXISTS db_course_conversions;
USE db_course_conversions;

DROP TABLE IF EXISTS student_purchases;
DROP TABLE IF EXISTS student_engagement;
DROP TABLE IF EXISTS student_info;

CREATE TABLE student_info (
  student_id INT PRIMARY KEY,
  date_registered DATE
);

CREATE TABLE student_engagement (
  student_id INT,
  date_watched DATE
);

CREATE TABLE student_purchases (
  purchase_id INT PRIMARY KEY,
  student_id INT,
  date_purchased DATE
);
