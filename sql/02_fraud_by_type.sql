SELECT type,
       COUNT(*) AS transactions,
       SUM(is_fraud) AS fraud_cases,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct,
       ROUND(100.0 * SUM(is_fraud) / SUM(SUM(is_fraud)) OVER (), 1) AS share_of_all_fraud_pct
FROM transactions
GROUP BY type
ORDER BY fraud_cases DESC;