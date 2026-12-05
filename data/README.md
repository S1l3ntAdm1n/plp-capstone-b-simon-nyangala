[README.md](https://github.com/user-attachments/files/35906058/README.md)
# PesaPap Capstone Dataset Documentation

## Data Source, Licence & Access
- **Source:** Synthetic Kenyan mobile-money dataset generated via `data/generate_capstone_data.py` (`seed = 77`), extending the PLP Week 5 PesaPap schema.
- **Licence:** Educational / Open use for PLP Data Analytics Capstone (`plp-capstone-b-simon-nyangala`).
- **Date Generated / Accessed:** 2026-12-05.
- **How to Reproduce:** Run `python data/generate_capstone_data.py` from the repository root to recreate `data/users.csv`, `data/transactions.csv`, and `data/experiment.csv`.

## Table Grain & Schema
1. **`data/users.csv` (3,500 rows):** One row per registered PesaPap user (`user_id`, `signup_date`, `county`, `acquisition_channel`, `device_os`).
2. **`data/transactions.csv` (14,000 rows):** One row per mobile-money transaction (`txn_id`, `user_id`, `txn_date`, `product`, `amount`).
3. **`data/experiment.csv` (3,500 rows):** One row per user assigned to the onboarding A/B test (`user_id`, `group`, `converted`).

## Ethics & Privacy Statement (Section 3.23 Compliance)
- **Personal / Sensitive Identifiers:** `user_id` is a direct account identifier linking users to financial transaction amounts, locations (`county`), and onboarding test outcomes. No names, phone numbers, national IDs, or M-Pesa/bank account numbers exist in the dataset.
- **Pseudonymisation Applied:** During cleaning (`src/cleaning.py`), raw `user_id` values are deterministically hashed with a salted SHA-256 function (`USR_<12-char-hex>`) into `anon_user_id`, and raw `user_id` is dropped from the analytical SQLite tables (`users`, `transactions`, `experiment`).
- **Aggregation in Outputs:** All charts, SQL summaries, Excel exports, and executive reports present aggregated metrics (counts, averages, percentages, and KES totals) with minimum cohort/segment sizes well above re-identification thresholds.
