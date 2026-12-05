# PesaPap Growth & Onboarding Analytics (`plp-capstone-b-simon-nyangala`)

## Business Problem
PesaPap's Head of Growth needed validated mobile-money KPIs, customer retention/segmentation insights, and an evidence-based decision on whether to roll out a simplified onboarding screen (**Group B**) over the control flow (**Group A**).

## Key Findings
- **Onboarding Experiment:** Conversion rose from **9.91%** (Group A) to **13.15%** (Group B), a **+32.8%** relative lift (**+3.25%** absolute lift, 95% CI: **+1.14%** to **+5.36%**, $p = 0.0032$).
- **Validated Volume:** **3,199** active buyers generated **9,634** valid transactions totaling **KES 12,839,857** (ATV: **KES 1,333**).
- **Headline Recommendation:** Roll out Group B onboarding to all new users with 30-day activation and KYC guardrails.

## Tools
Python (`pandas`, `numpy`, `scipy`, `matplotlib`, `seaborn`, `openpyxl`), SQLite (`pd.read_sql`).

## Repository Structure
- `README.md` and `requirements.txt`
- `data/README.md` and `data/generate_capstone_data.py`
- `src/cleaning.py`
- `notebooks/01_cleaning.ipynb`, `notebooks/02_eda.ipynb`, `notebooks/03_analysis.ipynb`
- `sql/queries.sql`
- `reports/executive_summary.md`, `reports/dashboard.png`, `reports/slides.pdf`, `reports/stakeholder_summary.xlsx`

## How to Run
```bash
git clone [https://github.com/Simon4702/plp-capstone-b-simon-nyangala.git](https://github.com/Simon4702/plp-capstone-b-simon-nyangala.git)
cd plp-capstone-b-simon-nyangala
pip install -r requirements.txt
python data/generate_capstone_data.py
```
## Dashboard Link
- **Visual Report / Dashboard:**<img width="2080" height="1360" alt="dashboard" src="https://github.com/user-attachments/assets/dbbe4ba0-cd67-4a7a-93ba-2225f8d911d0" />


## Author Details
- **Author:** Simon Nyambu Nyangala
- **GitHub:** [S1L3NTADM1N](https://github.com/S1LENTADM1N)
