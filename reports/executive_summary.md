[executive_summary.md](https://github.com/user-attachments/files/35906221/executive_summary.md)
# Executive Summary — PesaPap Growth & Onboarding Analytics

## Big Idea
Rolling out PesaPap's simplified onboarding screen (**Group B**) increases sign-up conversion from **9.91%** to **13.15%** (**+32.8% relative lift**, $p = 0.0032$), while filtering pre-signup transactions (`txn_date < signup_date`) keeps growth KPIs grounded in valid post-signup activity.

## Key Findings
- **Validated KPIs:** **3,500** registered users, **3,199** active buyers (**91.4%**), **9,634** valid transactions, **KES 12,839,857** total volume, **KES 1,333** ATV, and **KES 3,669** registered ARPU.
- **Experiment Lift:** Group B converted at **13.15%** vs. **9.91%** in Group A (**+3.25%** absolute lift; 95% CI: **+1.14%** to **+5.36%**; $\chi^2 = 8.70$, $p = 0.0032$).
- **Retention & Segments:** RFM scoring highlights Champions alongside At-Risk users; monthly cohort retention flags `2026-06` as partial (`2026-06-13` cutoff).

## Recommendations
1. **Launch Group B Onboarding:** Roll out the simplified flow to 100% of new sign-ups.
2. **Track Guardrails:** Monitor 7-day first-transaction activation, KYC completion, and fraud rates over 30 days.
3. **Fix Ingestion Timestamps:** Prevent transaction dates earlier than `signup_date` at ingestion.

## Business Impact
Across **3,500** sign-ups, a **3.25%** lift adds roughly **114** converted users (conservative 95% CI floor: **~40** users).

## Limitations
- Synthetic generator (`seed = 77`) excludes acquisition cost (CAC), seasonal holidays, and long-term post-June behavior.
- June 2026 data ends on `2026-06-13` and is incomplete.
