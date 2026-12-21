SELECT
    origin,
    COUNT(*) AS record_count
FROM flight_monthly_clean
WHERE origin IS NULL
   OR origin NOT REGEXP '^[A-Z]{3}$'
GROUP BY origin
ORDER BY record_count DESC;

SELECT
    dest,
    COUNT(*) AS record_count
FROM flight_monthly_clean
WHERE dest IS NULL
   OR dest NOT REGEXP '^[A-Z]{3}$'
GROUP BY dest
ORDER BY record_count DESC;

SELECT
    carrier,
    COUNT(*) AS record_count
FROM flight_monthly_clean
WHERE carrier IS NULL
   OR carrier NOT REGEXP '^[A-Z0-9]{2}$'
GROUP BY carrier
ORDER BY record_count DESC;

SELECT
    flight_num,
    COUNT(*) AS record_count
FROM flight_monthly_clean
WHERE flight_num IS NULL
   OR flight_num <= 0
GROUP BY flight_num
ORDER BY record_count DESC;

CREATE TABLE flight_analysis AS
SELECT *
FROM flight_monthly_clean
WHERE month IS NOT NULL
  AND carrier IS NOT NULL
  AND flight_num > 0
  AND origin IS NOT NULL
  AND dest IS NOT NULL
  AND arr_delay_avg IS NOT NULL
  AND arr_delay_median IS NOT NULL;
  
  SELECT
    COUNT(*) AS total_records,
    MIN(month) AS first_month,
    MAX(month) AS last_month,
    COUNT(DISTINCT carrier) AS total_carriers,
    COUNT(DISTINCT origin) AS origin_airports,
    COUNT(DISTINCT dest) AS destination_airports
FROM flight_analysis;

SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay,
    COUNT(*) AS total_records
FROM flight_analysis
GROUP BY carrier
ORDER BY average_delay DESC;

SELECT
    carrier,
    COUNT(*) AS delayed_flight_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
WHERE arr_delay_avg > 15
GROUP BY carrier
ORDER BY delayed_flight_records DESC;

SELECT
    month,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay,
    COUNT(*) AS total_records
FROM flight_analysis
GROUP BY month
ORDER BY average_delay DESC;

SELECT
    origin,
    dest,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay,
    COUNT(*) AS total_records
FROM flight_analysis
GROUP BY origin, dest
HAVING COUNT(*) >= 20
ORDER BY average_delay DESC
LIMIT 20;

SELECT
    carrier,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
HAVING COUNT(*) >= 100
ORDER BY average_delay DESC;

SELECT
    carrier,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
HAVING COUNT(*) >= 100
   AND AVG(arr_delay_avg) < 5
ORDER BY average_delay ASC;

SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
HAVING AVG(arr_delay_avg) > (
    SELECT AVG(arr_delay_avg)
    FROM flight_analysis
)
ORDER BY average_delay DESC;

SELECT
    carrier,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY average_delay DESC
LIMIT 5;

SELECT
    carrier,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY total_records DESC
LIMIT 5;

SELECT
    carrier,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY total_records DESC
LIMIT 5;

SELECT
    month,
    SUM(flights) AS total_flights,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY month
ORDER BY month;

SELECT
    month,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY month
HAVING AVG(arr_delay_avg) > (
    SELECT AVG(arr_delay_avg)
    FROM flight_analysis
)
ORDER BY average_delay DESC;

SELECT
    month,
    SUM(flights) AS total_flights,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY month
ORDER BY total_flights DESC
LIMIT 5;

SELECT
    carrier,
    SUM(flights) AS total_flights,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY total_flights DESC
LIMIT 5;

SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS carrier_avg_delay,
    ROUND(
        AVG(arr_delay_avg) - (
            SELECT AVG(arr_delay_avg)
            FROM flight_analysis
        ), 2
    ) AS difference_from_overall
FROM flight_analysis
GROUP BY carrier
ORDER BY difference_from_overall DESC;

SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay,
    CASE
        WHEN AVG(arr_delay_avg) < 5 THEN 'Low Delay'
        WHEN AVG(arr_delay_avg) < 15 THEN 'Moderate Delay'
        ELSE 'High Delay'
    END AS delay_category
FROM flight_analysis
GROUP BY carrier
ORDER BY average_delay DESC;

SELECT
    origin,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY origin
ORDER BY average_delay DESC
LIMIT 10;

SELECT
    dest,
    COUNT(*) AS total_records,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY dest
ORDER BY average_delay DESC
LIMIT 10;