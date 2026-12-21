SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay,
    RANK() OVER (
        ORDER BY AVG(arr_delay_avg) DESC
    ) AS delay_rank
FROM flight_analysis
GROUP BY carrier;

SELECT
    carrier,
    SUM(flights) AS total_flights,
    DENSE_RANK() OVER (
        ORDER BY SUM(flights) DESC
    ) AS flight_rank
FROM flight_analysis
GROUP BY carrier;

SELECT
    carrier,
    ROUND(AVG(dep_delay_avg), 2) AS average_departure_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY average_departure_delay DESC;

DESCRIBE flight_analysis;

SELECT
    carrier,
    ROUND(AVG(arr_delay_avg), 2) AS average_delay
FROM flight_analysis
GROUP BY carrier
ORDER BY average_delay DESC;

SELECT
    carrier,
    SUM(cancelled) AS cancelled_flights,
    SUM(flights) AS total_flights,
    ROUND(SUM(cancelled) * 100.0 / SUM(flights), 2) AS cancellation_rate
FROM flight_analysis
GROUP BY carrier
ORDER BY cancellation_rate DESC;

SELECT
    month,
    SUM(cancelled) AS cancelled_flights,
    SUM(flights) AS total_flights,
    ROUND(SUM(cancelled) * 100.0 / SUM(flights), 2) AS cancellation_rate
FROM flight_analysis
GROUP BY month
ORDER BY cancellation_rate DESC;