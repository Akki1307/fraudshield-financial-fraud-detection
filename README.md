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

## Results
Coming soon.