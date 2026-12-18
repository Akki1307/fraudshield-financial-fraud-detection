# FraudShield: Financial Fraud Detection

End-to-end fraud detection on 6.3M mobile-money transactions using SQL,
Python, XGBoost, SHAP, Power BI and Streamlit.

## Business Problem
A fintech company loses money to fraudulent transfers. The goal is to catch
as much fraud as possible while keeping false alarms low, and to estimate
the money saved.

## Dataset
PaySim synthetic mobile-money transactions (Kaggle):
https://www.kaggle.com/datasets/ealaxi/paysim1

6,362,620 transactions, 8,213 fraud cases (0.13%).
Download it and place it at `data/raw/paysim.csv`.

## Project Phases
- [x] Phase 1: Setup
- [ ] Phase 2: SQL analysis + EDA
- [ ] Phase 3: Feature engineering + baseline
- [ ] Phase 4: Modeling
- [ ] Phase 5: Explainability + cost analysis
- [ ] Phase 6: Power BI dashboard
- [ ] Phase 7: Streamlit app
- [ ] Phase 8: Final polish

## Tech Stack
Python, pandas, scikit-learn, XGBoost, SHAP, SQL, Power BI, Streamlit

## How to Run
```bash
git clone https://github.com/Akki1307/fraudshield-financial-fraud-detection.git
cd fraudshield-financial-fraud-detection
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```


## Key Findings (EDA + SQL)
1. Fraud occurs only in TRANSFER and CASH_OUT (4,097 and 4,116 cases); CASH_IN, DEBIT and PAYMENT have zero fraud.
2. TRANSFER has the highest fraud rate (0.77%), about 4x CASH_OUT (0.18%).
3. Fraud transactions are much larger: median 441K vs 75K for legitimate ones; the fraud rate reaches 6.46% above 5M.
4. Fraud peaks in the early-morning hours when legitimate traffic is lowest.
5. 97.6% of fraud empties the sender's account.

## Baselines to beat
| Detector | Flagged | Precision | Recall |
|---|---|---|---|
| Built-in isFlaggedFraud | 16 | 100% | 0.19% |
| SQL rule (account emptied) | 1,188,074 | 0.67% | 97.55% |

![Fraud by type](images/fraud_by_type.png)
![Fraud by hour](images/fraud_by_hour.png)

## Model Results (time-based split, test = later 20% of steps)

Random-model PR-AUC on the test set: 0.0077

| Features | Model | PR-AUC | Precision | Recall |
|---|---|---|---|---|
| Leak-safe | Logistic Regression | 0.082 | 0.032 | 0.710 |
| Leak-safe | Random Forest | 0.361 | 0.067 | 0.613 |
| Leak-safe | **XGBoost** | **0.397** | 0.044 | 0.660 |
| All columns | Random Forest | 1.000 | 0.9998 | 0.9995 |

**Data leakage finding:** PaySim's balance columns let models score near-perfectly
(Random Forest PR-AUC = 1.0), but this is a simulation artifact, not real fraud
behaviour. All reported results use the leak-safe feature set (type, amount, hour).
