WITH flagged AS (
    SELECT *,
           (type IN ('TRANSFER', 'CASH_OUT')
            AND oldbalance_org > 0
            AND newbalance_orig = 0) AS rule_flag
    FROM transactions
)
SELECT SUM(rule_flag::int)                                   AS flagged_transactions,
       SUM((rule_flag AND is_fraud = 1)::int)                AS fraud_caught,
       SUM(is_fraud)                                         AS total_fraud,
       ROUND(100.0 * SUM((rule_flag AND is_fraud = 1)::int)
             / SUM(rule_flag::int), 2)                       AS precision_pct,
       ROUND(100.0 * SUM((rule_flag AND is_fraud = 1)::int)
             / SUM(is_fraud), 2)                             AS recall_pct
FROM flagged;