-- Dubai Real Estate Market Analysis 2026: SQL queries (SQLite)

SELECT COUNT(*)                                        AS total_sales,
       ROUND(SUM(price_aed) / 1e9, 1)                   AS total_value_aed_bn,
       ROUND(AVG(price_aed))                            AS avg_price_aed,
       ROUND(AVG(price_per_sqft))                       AS avg_price_per_sqft,
       ROUND(100.0 * SUM(CASE WHEN offplan_ready = 'Off-Plan' THEN 1 ELSE 0 END) / COUNT(*), 1) AS offplan_pct,
       COUNT(DISTINCT area)                             AS areas
FROM sales;

WITH monthly AS (
    SELECT month, month_name,
           COUNT(*)                       AS sales,
           ROUND(SUM(price_aed) / 1e9, 1)  AS value_aed_bn,
           ROUND(AVG(price_per_sqft))      AS avg_ppsf
    FROM sales
    WHERE month <= 11
    GROUP BY month, month_name
)
SELECT month_name, sales, value_aed_bn, avg_ppsf,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY month))
             / LAG(sales) OVER (ORDER BY month), 1) AS sales_change_pct
FROM monthly
ORDER BY month;

SELECT area,
       COUNT(*)                                   AS sales,
       ROUND(AVG(price_aed))                      AS avg_price_aed,
       ROUND(AVG(price_per_sqft))                 AS avg_ppsf,
       ROUND(100.0 * SUM(offplan_ready = 'Off-Plan') / COUNT(*), 1) AS offplan_pct
FROM sales
GROUP BY area
ORDER BY sales DESC
LIMIT 10;

SELECT area,
       ROUND(AVG(CASE WHEN offplan_ready = 'Off-Plan' THEN price_per_sqft END)) AS offplan_ppsf,
       ROUND(AVG(CASE WHEN offplan_ready = 'Ready'    THEN price_per_sqft END)) AS ready_ppsf,
       ROUND(100.0 * (AVG(CASE WHEN offplan_ready = 'Off-Plan' THEN price_per_sqft END)
                    / AVG(CASE WHEN offplan_ready = 'Ready'    THEN price_per_sqft END) - 1), 1) AS offplan_premium_pct
FROM sales
GROUP BY area
HAVING SUM(offplan_ready = 'Off-Plan') >= 200
   AND SUM(offplan_ready = 'Ready')    >= 200
ORDER BY offplan_premium_pct DESC;

WITH area_stats AS (
    SELECT area, COUNT(*) AS sales, ROUND(AVG(price_per_sqft)) AS avg_ppsf
    FROM sales
    GROUP BY area
    HAVING COUNT(*) >= 500
)
SELECT RANK() OVER (ORDER BY avg_ppsf) AS cheapest_rank, area, sales, avg_ppsf
FROM area_stats
ORDER BY avg_ppsf;

WITH halves AS (
    SELECT area, price_per_sqft,
           CASE WHEN month <= 6 THEN 'H1' ELSE 'H2' END AS half
    FROM sales
    WHERE month <= 11
),
ranked AS (
    SELECT area, half, price_per_sqft,
           ROW_NUMBER() OVER (PARTITION BY area, half ORDER BY price_per_sqft) AS rn,
           COUNT(*)     OVER (PARTITION BY area, half)                          AS n
    FROM halves
),
medians AS (
    SELECT area, half, AVG(price_per_sqft) AS median_ppsf, MAX(n) AS sales
    FROM ranked
    WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
    GROUP BY area, half
)
SELECT h1.area,
       h1.median_ppsf AS h1_median_ppsf,
       h2.median_ppsf AS h2_median_ppsf,
       ROUND(100.0 * (h2.median_ppsf / h1.median_ppsf - 1), 1) AS growth_pct,
       h2.sales       AS h2_sales
FROM medians h1
JOIN medians h2 ON h1.area = h2.area AND h1.half = 'H1' AND h2.half = 'H2'
WHERE h1.sales >= 150 AND h2.sales >= 150
ORDER BY growth_pct DESC
LIMIT 15;

WITH halves AS (
    SELECT area, price_per_sqft, CASE WHEN month <= 6 THEN 'H1' ELSE 'H2' END AS half
    FROM sales WHERE month <= 11
),
ranked AS (
    SELECT area, half, price_per_sqft,
           ROW_NUMBER() OVER (PARTITION BY area, half ORDER BY price_per_sqft) AS rn,
           COUNT(*)     OVER (PARTITION BY area, half)                          AS n
    FROM halves
),
medians AS (
    SELECT area, half, AVG(price_per_sqft) AS median_ppsf, MAX(n) AS sales
    FROM ranked WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
    GROUP BY area, half
),
city AS (
    SELECT AVG(price_per_sqft) AS city_median
    FROM (SELECT price_per_sqft,
                 ROW_NUMBER() OVER (ORDER BY price_per_sqft) AS rn,
                 COUNT(*) OVER () AS n
          FROM sales)
    WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
)
SELECT h2.area,
       h2.median_ppsf                                           AS median_ppsf_now,
       ROUND(city.city_median)                                  AS city_median_ppsf,
       ROUND(100.0 * (h2.median_ppsf / h1.median_ppsf - 1), 1)  AS growth_pct,
       h2.sales                                                 AS h2_sales
FROM medians h1
JOIN medians h2 ON h1.area = h2.area AND h1.half = 'H1' AND h2.half = 'H2'
CROSS JOIN city
WHERE h1.sales >= 150
  AND h2.sales >= 300
  AND h2.median_ppsf < city.city_median
  AND h2.median_ppsf > h1.median_ppsf
ORDER BY growth_pct DESC;

WITH top_areas AS (
    SELECT area FROM sales GROUP BY area ORDER BY COUNT(*) DESC LIMIT 10
)
SELECT s.area,
       COUNT(*)                                                         AS sales,
       ROUND(100.0 * SUM(s.price_aed <= 1000000) / COUNT(*), 1)          AS pct_under_1m,
       ROUND(100.0 * SUM(s.rooms = 'Studio' AND s.price_aed <= 1000000)
                   / NULLIF(SUM(s.rooms = 'Studio'), 0), 1)                        AS studios_under_1m_pct,
       ROUND(100.0 * SUM(s.rooms = '1 B/R' AND s.price_aed <= 1000000)
                   / NULLIF(SUM(s.rooms = '1 B/R'), 0), 1)                         AS one_bed_under_1m_pct,
       ROUND(100.0 * SUM(s.rooms = '2 B/R' AND s.price_aed <= 1000000)
                   / NULLIF(SUM(s.rooms = '2 B/R'), 0), 1)              AS two_bed_under_1m_pct
FROM sales s
JOIN top_areas t ON s.area = t.area
GROUP BY s.area
ORDER BY pct_under_1m DESC;
