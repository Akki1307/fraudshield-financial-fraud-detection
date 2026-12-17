SELECT CASE
           WHEN amount < 10000   THEN '1. <10K'
           WHEN amount < 100000  THEN '2. 10K-100K'
           WHEN amount < 500000  THEN '3. 100K-500K'
           WHEN amount < 1000000 THEN '4. 500K-1M'
           WHEN amount < 5000000 THEN '5. 1M-5M'
           ELSE '6. >5M'
       END AS amount_band,
       COUNT(*) AS transactions,
       SUM(is_fraud) AS fraud_cases,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct
FROM transactions
WHERE type IN ('TRANSFER', 'CASH_OUT')
GROUP BY 1
ORDER BY 1;