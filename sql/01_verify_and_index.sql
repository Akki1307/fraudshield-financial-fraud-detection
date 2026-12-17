SELECT COUNT(*) AS total_rows,
       SUM(is_fraud) AS fraud_cases,
       ROUND(100.0 * SUM(is_fraud) / COUNT(*), 4) AS fraud_pct
FROM transactions;

CREATE INDEX idx_type_fraud ON transactions (type, is_fraud);
