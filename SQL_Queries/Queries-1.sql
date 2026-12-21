CREATE DATABASE airline_intelligence;
USE airline_intelligence;

-- SECTION 2: CREATE RAW DATA TABLE

CREATE TABLE raw_flight_monthly (
    month DATE,
    carrier VARCHAR(10),
    flight_num INT,
    origin VARCHAR(3),
    dest VARCHAR(3),
    flights INT,
    cancelled INT,
    diverted INT,
    on_time INT,
    late_30 INT,
    arr_delay_avg DECIMAL(10,2),
    arr_delay_median DECIMAL(10,2)
);
DESCRIBE raw_flight_monthly;

#check connection
SHOW VARIABLES LIKE 'secure_file_priv';

#import Data  -- Step 2 Import 580,791 records
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/all_flights_combined.csv'
INTO TABLE raw_flight_monthly
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    @month,
    carrier,
    flight_num,
    origin,
    dest,
    flights,
    cancelled,
    diverted,
    on_time,
    late_30,
    @arr_delay_avg,
    @arr_delay_median
)
SET
    month = STR_TO_DATE(@month, '%Y-%m-%d'),
    arr_delay_avg = NULLIF(@arr_delay_avg, ''),
    arr_delay_median = NULLIF(@arr_delay_median, '');
    
#Check the record count -- Step- 3 Verify record count and dataset coverage
SELECT COUNT(*) AS total_records
FROM raw_flight_monthly;
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT carrier) AS total_airlines,
    COUNT(DISTINCT origin) AS origin_airports,
    COUNT(DISTINCT dest) AS destination_airports,
    MIN(month) AS first_month,
    MAX(month) AS last_month
FROM raw_flight_monthly;

# Step - 4 Data quality checks
-- Step 4.1: Check missing values

SELECT
    COUNT(*) AS total_records,
    SUM(month IS NULL) AS missing_month,
    SUM(carrier IS NULL) AS missing_carrier,
    SUM(flight_num IS NULL) AS missing_flight_num,
    SUM(origin IS NULL) AS missing_origin,
    SUM(dest IS NULL) AS missing_dest,
    SUM(arr_delay_avg IS NULL) AS missing_avg_delay,
    SUM(arr_delay_median IS NULL) AS missing_median_delay
FROM raw_flight_monthly;

-- Step 4.2: Check duplicate records

SELECT
    month,
    carrier,
    flight_num,
    origin,
    dest,
    COUNT(*) AS duplicate_count
FROM raw_flight_monthly
GROUP BY
    month,
    carrier,
    flight_num,
    origin,
    dest
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Step 4.3: Check invalid values
SELECT
    SUM(flights < 0) AS negative_flights,
    SUM(cancelled < 0) AS negative_cancelled,
    SUM(diverted < 0) AS negative_diverted,
    SUM(on_time < 0) AS negative_on_time,
    SUM(late_30 < 0) AS negative_late_flights
FROM raw_flight_monthly;

-- Step 4.4: Check logical inconsistencies
SELECT *
FROM raw_flight_monthly
WHERE cancelled > flights
   OR diverted > flights
   OR on_time > flights;
   
-- Step 4.5
SELECT
    COUNT(*) AS total_records,
    SUM(arr_delay_avg < 0) AS negative_avg_delay,
    SUM(arr_delay_median < 0) AS negative_median_delay
FROM raw_flight_monthly;

-- Step 4.6: Check missing delay values

SELECT
    COUNT(*) AS total_records,
    SUM(arr_delay_avg IS NULL) AS null_avg_delay,
    SUM(arr_delay_median IS NULL) AS null_median_delay
FROM raw_flight_monthly;

-- Step 4.7: Investigate missing delay records

SELECT
    cancelled,
    diverted,
    COUNT(*) AS record_count
FROM raw_flight_monthly
WHERE arr_delay_avg IS NULL
   OR arr_delay_median IS NULL
GROUP BY cancelled, diverted
ORDER BY record_count DESC;

-- Step 4.8: Check cancellation and diversion values

SELECT
    cancelled,
    diverted,
    COUNT(*) AS record_count
FROM raw_flight_monthly
GROUP BY cancelled, diverted
ORDER BY cancelled DESC, diverted DESC;

-- Step 4.9: Check minimum and maximum values

SELECT
    MIN(cancelled) AS min_cancelled,
    MAX(cancelled) AS max_cancelled,
    MIN(diverted) AS min_diverted,
    MAX(diverted) AS max_diverted
FROM raw_flight_monthly;

-- Step 4.10: Check flight count consistency

SELECT
    COUNT(*) AS total_records,
    SUM(
        flights - (on_time + late_30 + cancelled + diverted)
    ) AS total_difference
FROM raw_flight_monthly;

SELECT
    COUNT(*) AS inconsistent_records
FROM raw_flight_monthly
WHERE flights <> (on_time + late_30 + cancelled + diverted);

SELECT
    month,
    carrier,
    origin,
    dest,
    flights,
    on_time,
    late_30,
    cancelled,
    diverted,
    (on_time + late_30 + cancelled + diverted) AS calculated_flights
FROM raw_flight_monthly
WHERE flights <> (on_time + late_30 + cancelled + diverted)
LIMIT 20;

SELECT
    CASE
        WHEN flights > (on_time + late_30 + cancelled + diverted)
            THEN 'Flight count is higher'
        WHEN flights < (on_time + late_30 + cancelled + diverted)
            THEN 'Category count is higher'
        ELSE 'Matched'
    END AS mismatch_type,
    COUNT(*) AS record_count
FROM raw_flight_monthly
GROUP BY mismatch_type;

SELECT
    flights - (on_time + late_30 + cancelled + diverted) AS flight_difference,
    COUNT(*) AS record_count
FROM raw_flight_monthly
WHERE flights > (on_time + late_30 + cancelled + diverted)
GROUP BY flight_difference
ORDER BY record_count DESC
LIMIT 20;

SELECT
    carrier,
    COUNT(*) AS inconsistent_records,
    ROUND(AVG(flights - (on_time + late_30 + cancelled + diverted)), 2)
        AS avg_flight_difference
FROM raw_flight_monthly
WHERE flights > (on_time + late_30 + cancelled + diverted)
GROUP BY carrier
ORDER BY inconsistent_records DESC;

SELECT
    month,
    COUNT(*) AS inconsistent_records,
    ROUND(AVG(
        flights - (on_time + late_30 + cancelled + diverted)
    ), 2) AS avg_difference
FROM raw_flight_monthly
WHERE flights > (on_time + late_30 + cancelled + diverted)
GROUP BY month
ORDER BY month;

SELECT
    COUNT(*) AS inconsistent_records,
    SUM(on_time IS NULL) AS missing_on_time,
    SUM(late_30 IS NULL) AS missing_late,
    SUM(cancelled IS NULL) AS missing_cancelled,
    SUM(diverted IS NULL) AS missing_diverted
FROM raw_flight_monthly
WHERE flights > (on_time + late_30 + cancelled + diverted);

SELECT
    SUM(flights) AS total_flights,
    SUM(on_time) AS total_on_time,
    SUM(late_30) AS total_late,
    SUM(cancelled) AS total_cancelled,
    SUM(diverted) AS total_diverted,
    SUM(on_time + late_30 + cancelled + diverted) AS total_categories
FROM raw_flight_monthly;