USE magnum;

CREATE TABLE IF NOT EXISTS sales_raw (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    report_date  VARCHAR(20),
    hall         VARCHAR(30),
    waiter       VARCHAR(60),
    category     VARCHAR(40),
    checks_count VARCHAR(10),
    revenue      VARCHAR(20)
);

SELECT COUNT(*) AS empty_revenue_cnt
FROM sales_raw
WHERE revenue IS NULL OR TRIM(revenue) = '';

SELECT report_date,
       ISNULL(revenue) AS flag_null,
       COALESCE(NULLIF(TRIM(revenue),''), '0') AS revenue_fixed
FROM sales_raw;

SELECT report_date, hall, waiter, category, checks_count, revenue, COUNT(*) AS cnt
FROM sales_raw
GROUP BY report_date, hall, waiter, category, checks_count, revenue
HAVING COUNT(*) > 1;

DELETE s1 FROM sales_raw s1
JOIN sales_raw s2
  ON s1.report_date = s2.report_date AND s1.hall = s2.hall
 AND s1.waiter = s2.waiter AND s1.category = s2.category
 AND IFNULL(s1.checks_count,'') = IFNULL(s2.checks_count,'')
 AND IFNULL(s1.revenue,'') = IFNULL(s2.revenue,'')
 AND s1.id > s2.id;

UPDATE sales_raw SET hall = 'VIP'      WHERE TRIM(LOWER(hall)) IN ('vip', 'vip зал');
UPDATE sales_raw SET hall = 'Основной' WHERE TRIM(LOWER(hall)) = 'main';
UPDATE sales_raw SET category = 'Десерты' WHERE TRIM(category) = 'Десерт';
UPDATE sales_raw SET waiter = 'Не назначен' WHERE waiter IS NULL OR TRIM(waiter) = '';

SELECT DISTINCT s.category
FROM sales_raw s LEFT JOIN categories c ON s.category = c.category_name
WHERE c.category_id IS NULL;

CREATE TABLE IF NOT EXISTS sales_clean (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    report_date  DATE,
    hall         VARCHAR(20),
    waiter       VARCHAR(60),
    category     VARCHAR(40),
    checks_count INT,
    revenue      DECIMAL(12,2)
);

INSERT INTO sales_clean (report_date, hall, waiter, category, checks_count, revenue)
SELECT STR_TO_DATE(report_date, '%d.%m.%Y'),
       hall, waiter, category,
       CAST(NULLIF(TRIM(checks_count),'') AS UNSIGNED),
       CONVERT(NULLIF(REPLACE(TRIM(revenue), ',', '.'), ''), DECIMAL(12,2))
FROM sales_raw;

SELECT AVG(revenue) AS avg_rev, STDDEV(revenue) AS std_rev FROM sales_clean;

SELECT * FROM sales_clean
WHERE revenue > (SELECT AVG(revenue) + 3 * STDDEV(revenue) FROM sales_clean);

DELETE FROM sales_clean
WHERE revenue > (SELECT t.lim FROM
      (SELECT AVG(revenue) + 3 * STDDEV(revenue) AS lim FROM sales_clean) t);

SELECT COUNT(*)  AS n,
       AVG(revenue)    AS mean_value,
       STDDEV(revenue) AS std_dev,
       MIN(revenue)    AS min_value,
       MAX(revenue)    AS max_value,
       MEDIAN(revenue) AS median_value
FROM sales_clean;

SELECT revenue AS mode_value, COUNT(*) AS cnt
FROM sales_clean GROUP BY revenue ORDER BY cnt DESC LIMIT 1;

SELECT q AS quartile_no, MIN(revenue) AS q_min, MAX(revenue) AS q_max
FROM (SELECT revenue, NTILE(4) OVER (ORDER BY revenue) AS q FROM sales_clean) t
GROUP BY q;

SELECT waiter, SUM(revenue) AS revenue,
       DENSE_RANK() OVER (ORDER BY SUM(revenue) DESC) AS rnk
FROM sales_clean GROUP BY waiter;

SELECT report_date, revenue,
       NTILE(4) OVER (ORDER BY revenue) AS day_group
FROM sales_clean;

SELECT report_date, revenue,
       LAG(revenue) OVER (ORDER BY report_date) AS prev_day_revenue,
       revenue - LAG(revenue) OVER (ORDER BY report_date) AS day_change
FROM sales_clean;

SELECT report_date, revenue,
       AVG(revenue) OVER (ORDER BY report_date
                          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3
FROM sales_clean;