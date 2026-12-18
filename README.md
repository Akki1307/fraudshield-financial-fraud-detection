# FraudShield: Financial Fraud Detection

End-to-end fraud detection on 6.3M mobile-money transactions using SQL (PostgreSQL),
Python, XGBoost and SHAP, with Power BI and Streamlit stages to follow.

## Business Problem

A fintech company loses money to fraudulent transfers. The goal is to catch as much
fraud as possible while keeping the number of manual reviews low, and to estimate the
fraud value saved. Fraud analysts can only review a limited number of alerts, so every
result is reported at a fixed **alert budget** (for example, the top 1% of transactions
ranked by risk).

## Dataset

PaySim synthetic mobile-money transactions (Kaggle):
https://www.kaggle.com/datasets/ealaxi/paysim1

- 6,362,620 transactions, 8,213 fraud cases (0.13%)
- Columns: `step` (hour of simulation), `type`, `amount`, sender and receiver account
  names and balances, `isFraud`, `isFlaggedFraud`
- No missing values and no duplicate rows
- The CSV is not stored in this repo (about 470 MB). Download it and place it at
  `data/raw/paysim.csv`.

## Project Status

- [x] Phase 1: Setup (repo, environment, data load)
- [x] Phase 2: SQL analysis + EDA
- [x] Phase 3: Feature engineering + time-based split
- [x] Phase 4: Modeling (with and without leaky features)
- [x] Phase 5: Cost analysis + explainability (SHAP)
- [ ] Phase 6: Power BI dashboard
- [ ] Phase 7: Streamlit demo app
- [ ] Phase 8: Final polish

## Tech Stack

Python 3.10, pandas, scikit-learn, XGBoost, SHAP, PostgreSQL 17, SQL,
Jupyter (VS Code). Planned: Power BI, Streamlit.

## Repository Structure

```
fraudshield-financial-fraud-detection/
├── data/
│   ├── raw/            # paysim.csv (not tracked)
│   └── processed/      # train/test splits (not tracked)
├── notebooks/
│   ├── 00_setup_check.ipynb
│   ├── 01_eda.ipynb
│   ├── 02_features.ipynb
│   ├── 03_modeling.ipynb
│   ├── 04_threshold_cost.ipynb
│   └── 05_explainability.ipynb
├── sql/                # PostgreSQL analysis queries (01 to 06)
├── models/             # saved XGBoost model
├── images/             # charts used in this README
├── dashboard/          # Power BI (planned)
├── app/                # Streamlit app (planned)
└── requirements.txt
```

## How to Run

```bash
git clone https://github.com/Akki1307/fraudshield-financial-fraud-detection.git
cd fraudshield-financial-fraud-detection
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

1. Download PaySim from Kaggle and save it as `data/raw/paysim.csv`.
2. (Optional, for the SQL queries) create a PostgreSQL database named `fraudshield`,
   create the `transactions` table, and load the CSV with `\copy`.
3. Run the notebooks in order, `01_eda` through `05_explainability`.

---

## Phase 2: Key Findings (EDA + SQL)

1. Fraud occurs only in TRANSFER (4,097 cases) and CASH_OUT (4,116 cases). CASH_IN,
   DEBIT and PAYMENT, which make up about 57% of all transactions, contain no fraud.
2. TRANSFER has the highest fraud rate (0.77%), about 4x CASH_OUT (0.18%).
3. Fraudulent transactions are much larger: median 441K versus 75K for legitimate ones.
   Among TRANSFER and CASH_OUT, the fraud rate reaches 6.46% for amounts above 5M.
4. Fraud *rate* peaks in the early-morning hours (up to 58% at 5 AM), but the number of
   fraud cases per hour is roughly constant (274 to 375) while legitimate volume drops
   by over 99% overnight. PaySim injects fraud at a steady rate, so this is a simulation
   artifact, not evidence that fraudsters act at night.
5. 97.6% of fraud (8,012 of 8,213 cases) empties the sender's account, but that pattern
   alone is a weak detector (see baselines).

![Fraud by type](images/fraud_by_type.png)
![Fraud by hour](images/fraud_by_hour.png)

### Dataset quirk: fraud is injected at a steady rate

PaySim produces about 240 to 280 fraud cases per day regardless of how many legitimate
transactions occur. On low-volume days the fraud *rate* is very high (5.7% on day 18,
100% on day 30). This inflates the fraud rate in the later part of the data and is the
reason the test period (0.771%) has a higher fraud rate than the training period
(0.178%). Every PR-AUC below is therefore shown next to the random-model baseline, and
a "normal-volume" test subset (days with more than 100K transactions: 349,818 rows,
570 fraud cases) is used as a robustness check.

### Baselines to beat

| Detector | Alerts | Precision | Recall | Data |
|---|---|---|---|---|
| Built-in `isFlaggedFraud` | 16 | 100% | 0.19% | full dataset |
| SQL rule: account emptied (TRANSFER / CASH_OUT) | 1,188,074 | 0.67% | 97.55% | full dataset |
| SQL rule: account emptied | 244,957 | 1.69% | 97.06% | test period |

The built-in flag is precise but nearly blind. The SQL rule catches almost everything
but needs about 1.2M alerts, which no fraud team could review.

---

## Phase 3: Features and Time-Based Split

- Only TRANSFER and CASH_OUT are modeled (2,770,409 rows, 8,213 fraud cases), since the
  other three types never contain fraud.
- **Time-based split** instead of a random split, as a real system would be used:
  train on steps up to 354, test on later steps.

| Split | Rows | Fraud cases | Fraud rate |
|---|---|---|---|
| Train | 2,217,905 | 3,955 | 0.178% |
| Test | 552,504 | 4,258 | 0.771% |

- **Feature set B (leak-safe, 4 features):** transaction type, amount, log(amount),
  hour of day.
- **Feature set A (all columns, 10 features):** set B plus the four balance columns and
  two balance-error features. This set is used only to demonstrate data leakage.

---

## Phase 4: Modeling

Class imbalance (about 1 fraud per 560 legitimate transactions in training) is handled
with class weights: balanced weights for Logistic Regression and Random Forest, and
`scale_pos_weight` of about 560 for XGBoost. Models are evaluated on the later test
period using PR-AUC, which is more informative than accuracy for rare events.

Random-model PR-AUC on the test set: **0.0077** (0.0016 on the normal-volume subset).
Precision and recall below use a fixed 0.5 probability cutoff.

| Features | Model | PR-AUC | Precision | Recall |
|---|---|---|---|---|
| Leak-safe | Logistic Regression | 0.082 | 0.032 | 0.710 |
| Leak-safe | Random Forest | 0.361 | 0.067 | 0.613 |
| Leak-safe | **XGBoost** | **0.397** | 0.044 | 0.660 |
| All columns | Logistic Regression | 0.735 | 0.131 | 0.932 |
| All columns | Random Forest | 1.000 | 0.9998 | 0.9995 |
| All columns | XGBoost | 0.998 | 0.961 | 0.992 |

On the normal-volume subset, the leak-safe PR-AUC values are 0.030 (Logistic
Regression), 0.357 (Random Forest) and 0.391 (XGBoost), so the results are not driven
by the sparse days.

### Data leakage finding

Using the balance columns, Random Forest reaches PR-AUC 1.0, a perfect score. This is
not real fraud detection: PaySim's balance columns carry a simulation artifact (fraud
transactions are cancelled, so balances behave unlike real accounts). **All results
below use the leak-safe feature set.**

Tree models beat Logistic Regression on the leak-safe features (0.36 to 0.40 versus
0.08), so fraud depends on non-linear combinations of amount, type and hour. Precision
at the fixed 0.5 cutoff is low largely because class weights inflate predicted
probabilities; the alert-budget analysis below avoids this by ranking transactions.

---

## Phase 5: Business Impact and Explainability

![Precision-Recall curve](images/pr_curve_xgb_safe.png)

### Alert-budget analysis (test period, leak-safe XGBoost)

Transactions are ranked by model score and only the top share is reviewed. The
"amount only" column ranks by transaction amount alone (a trivial baseline).

| Alert budget | Cases caught: model | amount-only | Value caught: model | amount-only |
|---|---|---|---|---|
| Top 0.5% | 37.7% | 11.7% | 62.8% | 58.9% |
| Top 1% | 44.2% | 15.6% | 72.2% | 67.5% |
| Top 2% | 49.3% | 21.8% | 81.3% | 76.9% |
| Top 5% | 57.4% | 33.7% | 89.7% | 87.3% |
| Top 10% | 64.3% | 46.1% | 92.6% | 93.5% |
| Top 25% | 77.7% | 59.4% | 96.5% | 97.0% |

- At a 1% alert budget the model finds about 44% of fraud cases (random review would
  find 1%), about 2.8x more than ranking by amount alone. Precision there is 34%.
- Ranking by amount alone captures most fraud *value* in this synthetic data, because
  fraud is concentrated in large transfers. The model's main gain is finding more fraud
  *cases* per alert.
- At the same alert volume as the SQL rule (44% of transactions), the rule catches more
  fraud cases (97% versus 87%) but less fraud value (84% versus 98%). More importantly,
  a rule that flags 44% of transactions is unusable in practice; the model works at
  small budgets.

### Cost sensitivity

Review cost is expressed as a percentage of the average fraud amount (about 1.57M in
the test period). Net value saved = fraud value stopped minus review cost, as a share
of total fraud value.

| Review cost (% of avg fraud) | Model alerts | Model recall | Net value saved: model | Net value saved: SQL rule |
|---|---|---|---|---|
| 0.06% | 36.8% of txns | 83.9% | 94.8% | 80.5% |
| 0.64% | 5.8% | 58.6% | 85.9% | 47.6% |
| 3.2% | 1.8% | 48.6% | 73.5% | -98.6% |
| 6.4% | 1.4% | 46.8% | 66.8% | -281.3% |

The model beats the rule at every cost level, and the rule loses money once reviews
become expensive.

**Assumptions and limitations:** flagged fraud is assumed to be blocked before the money
leaves; each alert has a fixed review cost; the operating point is chosen on the same
test period it is reported on (slightly optimistic); and PaySim is synthetic, so
absolute numbers will not transfer to real data.

### Explainability (SHAP)

SHAP values come from XGBoost's native `pred_contribs`, because the installed
`shap` 0.49.1 `TreeExplainer` cannot read models saved by XGBoost 3.2. Values are in
log-odds.

![SHAP summary](images/shap_summary.png)

- Hour and amount are the strongest drivers; transaction type matters least.
- Large amounts push the score toward fraud, consistent with the EDA.
- **Caught example:** an 8.5M CASH_OUT at 5 AM scored 1.0; every feature pushed toward
  fraud.
- **Missed example:** a transaction of about 111K at 9 PM scored 0.007. Amount and hour
  both looked normal, which shows the model's blind spot: mid-sized, evening-time fraud
  resembles normal traffic.

![Caught fraud](images/shap_waterfall_caught.png)
![Missed fraud](images/shap_waterfall_missed.png)

**Caveat on the hour feature:** because PaySim injects fraud at a constant rate while
legitimate traffic falls overnight, the model's reliance on `hour` reflects a simulation
artifact rather than real-world behaviour. Retraining without `hour` lowers PR-AUC from
0.397 to 0.250, which is still about 32x the random baseline of 0.0077. The 0.25 figure
is the more conservative expectation from amount and type alone.

---

## Coming Next

- Phase 6: Power BI dashboard (KPIs, fraud patterns, model performance, alert queue)
- Phase 7: Streamlit app for scoring a transaction with an explanation
- Phase 8: Final README polish and architecture diagram

## License

MIT