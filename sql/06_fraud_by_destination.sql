SELECT name_dest,
       COUNT(*) AS fraud_transactions,
       ROUND(SUM(amount), 0) AS total_fraud_amount
FROM transactions
WHERE is_fraud = 1
GROUP BY name_dest
HAVING COUNT(*) > 1
ORDER BY fraud_transactions DESC, total_fraud_amount DESC
LIMIT 20;