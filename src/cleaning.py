import hashlib
import pandas as pd


def pseudonymise_user_id(user_id: int, salt: str = "pesapap_capstone_77") -> str:
    digest = hashlib.sha256(f"{salt}:{int(user_id)}".encode("utf-8")).hexdigest()[:12]
    return f"USR_{digest}"


def clean_pesapap_data(
    users_df: pd.DataFrame,
    txns_df: pd.DataFrame,
    exp_df: pd.DataFrame,
) -> tuple[dict[str, pd.DataFrame], pd.DataFrame]:
    """Audit, clean, and pseudonymise PesaPap tables; return (clean_tables, cleaning_log)."""
    log_entries: list[dict[str, object]] = []

    # 1. Deduplicate primary keys
    u_before, t_before, e_before = len(users_df), len(txns_df), len(exp_df)
    u = users_df.drop_duplicates(subset=["user_id"]).copy()
    t = txns_df.drop_duplicates(subset=["txn_id"]).copy()
    e = exp_df.drop_duplicates(subset=["user_id"]).copy()
    log_entries.append({
        "step": "deduplicate_primary_keys",
        "table": "all",
        "rows_before": u_before + t_before + e_before,
        "rows_after": len(u) + len(t) + len(e),
        "rows_removed": (u_before - len(u)) + (t_before - len(t)) + (e_before - len(e)),
        "justification": "Ensure unique user_id and txn_id primary keys.",
    })

    # 2. Standardise categorical labels and parse dates/amounts
    for col in ["county", "acquisition_channel"]:
        u[col] = u[col].astype(str).str.strip().str.title()
    u["device_os"] = u["device_os"].astype(str).str.strip()
    u["signup_dt"] = pd.to_datetime(u["signup_date"], errors="coerce")

    t["product"] = t["product"].astype(str).str.strip().str.title()
    t["txn_dt"] = pd.to_datetime(t["txn_date"], errors="coerce")
    t["amount"] = pd.to_numeric(t["amount"], errors="coerce")

    # 3. Remove missing critical values or non-positive amounts
    t_valid_before = len(t)
    t = t.dropna(subset=["txn_id", "user_id", "txn_dt", "amount"])
    t = t[t["amount"] > 0].copy()
    log_entries.append({
        "step": "remove_invalid_amounts_or_nulls",
        "table": "transactions",
        "rows_before": t_valid_before,
        "rows_after": len(t),
        "rows_removed": t_valid_before - len(t),
        "justification": "Drop transactions with null fields or amount <= 0 KES.",
    })

    # 4. Enforce referential integrity & post-signup date consistency
    t_merged = t.merge(u[["user_id", "signup_dt"]], on="user_id", how="inner")
    t_date_before = len(t_merged)
    t_clean_raw = t_merged[t_merged["txn_dt"] >= t_merged["signup_dt"]].copy()
    log_entries.append({
        "step": "enforce_post_signup_consistency",
        "table": "transactions",
        "rows_before": t_date_before,
        "rows_after": len(t_clean_raw),
        "rows_removed": t_date_before - len(t_clean_raw),
        "justification": "Exclude transactions timestamped prior to user signup_date.",
    })

    # 5. Pseudonymise user_id -> anon_user_id and drop raw user_id
    id_lookup = {int(uid): pseudonymise_user_id(int(uid)) for uid in u["user_id"]}
    u["anon_user_id"] = u["user_id"].map(id_lookup)
    t_clean_raw["anon_user_id"] = t_clean_raw["user_id"].map(id_lookup)
    e["anon_user_id"] = e["user_id"].map(id_lookup)

    u_final = u[["anon_user_id", "signup_date", "county", "acquisition_channel", "device_os"]].copy()
    t_final = t_clean_raw[["txn_id", "anon_user_id", "txn_date", "product", "amount"]].copy()
    e_final = e[["anon_user_id", "group", "converted"]].copy()
    log_entries.append({
        "step": "pseudonymise_user_identifiers",
        "table": "all",
        "rows_before": len(u_final) + len(t_final) + len(e_final),
        "rows_after": len(u_final) + len(t_final) + len(e_final),
        "rows_removed": 0,
        "justification": "Replace raw user_id with salted SHA-256 anon_user_id for privacy.",
    })

    clean_tables = {
        "users": u_final,
        "transactions": t_final,
        "experiment": e_final,
    }
    return clean_tables, pd.DataFrame(log_entries)
