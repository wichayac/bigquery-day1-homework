-- ============================================================
-- Day 1 Homework: BigQuery SQL Analysis (GSP072 Extension)
-- Datasets:
--   1. babynames.names_2014 (and babynames.names_2015 for Bonus)
--   2. bigquery-public-data.samples.natality
-- ============================================================


-- ------------------------------------------------------------
-- ข้อ 1: [babynames] ชื่อผู้หญิง (gender = 'F') ยอดนิยม 10 อันดับแรก พร้อมจำนวน
-- ------------------------------------------------------------
SELECT
  name,
  count
FROM `babynames.names_2014`
WHERE gender = 'F'
ORDER BY count DESC
LIMIT 10;


-- ------------------------------------------------------------
-- ข้อ 2: [babynames] แต่ละเพศมีกี่ชื่อ และยอด count รวมเท่าไร (GROUP BY gender)
-- ------------------------------------------------------------
SELECT
  gender,
  COUNT(DISTINCT name) AS unique_names,
  SUM(count) AS total_count
FROM `babynames.names_2014`
GROUP BY gender
ORDER BY gender;


-- ------------------------------------------------------------
-- ข้อ 3: [babynames] หาชื่อ unisex — ชื่อที่มีทั้งเพศ M และ F
-- ------------------------------------------------------------
SELECT
  name,
  SUM(IF(gender = 'F', count, 0)) AS female_count,
  SUM(IF(gender = 'M', count, 0)) AS male_count,
  SUM(count) AS total_count
FROM `babynames.names_2014`
GROUP BY name
HAVING COUNT(DISTINCT gender) = 2
ORDER BY total_count DESC
LIMIT 20;
-- หมายเหตุ: เอา LIMIT 20 ออกได้หากต้องการดูรายชื่อ unisex ทั้งหมด


-- ------------------------------------------------------------
-- ข้อ 4: [natality] น้ำหนักแรกเกิดเฉลี่ย (weight_pounds) แยกตามปี (year)
-- ------------------------------------------------------------
SELECT
  year,
  ROUND(AVG(weight_pounds), 4) AS avg_weight_pounds,
  COUNT(weight_pounds) AS valid_records
FROM `bigquery-public-data.samples.natality`
WHERE weight_pounds IS NOT NULL
GROUP BY year
ORDER BY year ASC;


-- ------------------------------------------------------------
-- ข้อ 5: [natality] 10 รัฐ (state) ที่มีจำนวนบันทึกมากที่สุด (WHERE state IS NOT NULL)
-- ------------------------------------------------------------
SELECT
  state,
  COUNT(*) AS total_records
FROM `bigquery-public-data.samples.natality`
WHERE state IS NOT NULL
GROUP BY state
ORDER BY total_records DESC
LIMIT 10;


-- ------------------------------------------------------------
-- โจทย์เสริม (Bonus): เทียบชื่ออันดับ 1 ของปี 2014 กับ 2015 แยกตามเพศ
-- ------------------------------------------------------------
WITH ranked_2014 AS (
  SELECT
    gender,
    name,
    count,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY count DESC) AS rn
  FROM `babynames.names_2014`
),
ranked_2015 AS (
  SELECT
    gender,
    name,
    count,
    ROW_NUMBER() OVER (PARTITION BY gender ORDER BY count DESC) AS rn
  FROM `babynames.names_2015`
)
SELECT
  y14.gender,
  y14.name AS top1_name_2014,
  y14.count AS count_2014,
  y15.name AS top1_name_2015,
  y15.count AS count_2015,
  (y15.count - y14.count) AS count_diff,
  ROUND(SAFE_DIVIDE(y15.count - y14.count, y14.count) * 100, 2) AS pct_change
FROM ranked_2014 AS y14
INNER JOIN ranked_2015 AS y15
  ON y14.gender = y15.gender
WHERE y14.rn = 1
  AND y15.rn = 1
ORDER BY y14.gender;