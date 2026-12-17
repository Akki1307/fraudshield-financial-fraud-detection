SELECT step % 24 AS hour_of_day,
       COUNT(*) AS transactions,
       SUM(is_fraud) AS fraud_cases,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM transactions
GROUP BY step % 24
ORDER BY hour_of_day;