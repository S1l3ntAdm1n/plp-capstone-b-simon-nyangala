-- Query 1: Product volume and average transaction size for high-volume products (GROUP BY + HAVING + JOIN)
SELECT
    t.product,
    COUNT(*) AS txn_count,
    COUNT(DISTINCT t.anon_user_id) AS active_users,
    ROUND(SUM(t.amount), 2) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_kes
FROM transactions t
JOIN users u ON t.anon_user_id = u.anon_user_id
GROUP BY t.product
HAVING SUM(t.amount) > 500000
ORDER BY total_volume_kes DESC;

-- Query 2: Regional and acquisition channel revenue contribution (Multi-column JOIN + GROUP BY)
SELECT
    u.county,
    u.acquisition_channel,
    COUNT(DISTINCT u.anon_user_id) AS active_users,
    COUNT(t.txn_id) AS txn_count,
    ROUND(SUM(t.amount), 2) AS total_volume_kes
FROM users u
JOIN transactions t ON u.anon_user_id = t.anon_user_id
GROUP BY u.county, u.acquisition_channel
ORDER BY total_volume_kes DESC;

-- Query 3: Monthly transaction volume, cumulative running total, and month-over-month change (CTE + Window Functions + LAG)
WITH monthly_stats AS (
    SELECT
        strftime('%Y-%m', txn_date) AS txn_month,
        COUNT(*) AS txn_count,
        COUNT(DISTINCT anon_user_id) AS active_users,
        ROUND(SUM(amount), 2) AS monthly_volume_kes
    FROM transactions
    GROUP BY strftime('%Y-%m', txn_date)
)
SELECT
    txn_month,
    txn_count,
    active_users,
    monthly_volume_kes,
    ROUND(SUM(monthly_volume_kes) OVER (ORDER BY txn_month), 2) AS cumulative_volume_kes,
    ROUND(
        100.0 * (monthly_volume_kes - LAG(monthly_volume_kes) OVER (ORDER BY txn_month))
        / NULLIF(LAG(monthly_volume_kes) OVER (ORDER BY txn_month), 0),
        2
    ) AS mom_growth_pct,
    RANK() OVER (ORDER BY monthly_volume_kes DESC) AS volume_rank
FROM monthly_stats
ORDER BY txn_month;

-- Query 4: Device OS performance and average spend per active user (LEFT JOIN + COALESCE)
SELECT
    u.device_os,
    COUNT(DISTINCT u.anon_user_id) AS registered_users,
    COUNT(DISTINCT t.anon_user_id) AS active_buyers,
    COUNT(t.txn_id) AS txn_count,
    COALESCE(ROUND(SUM(t.amount), 2), 0.0) AS total_volume_kes
FROM users u
LEFT JOIN transactions t ON u.anon_user_id = t.anon_user_id
GROUP BY u.device_os
ORDER BY total_volume_kes DESC;

-- Query 5: Onboarding A/B test conversion rate and post-signup transaction volume by group (JOIN + Aggregation)
SELECT
    e."group" AS experiment_group,
    COUNT(DISTINCT e.anon_user_id) AS assigned_users,
    SUM(e.converted) AS converted_users,
    ROUND(100.0 * AVG(e.converted), 2) AS conversion_rate_pct,
    COUNT(t.txn_id) AS post_signup_txns,
    COALESCE(ROUND(SUM(t.amount), 2), 0.0) AS post_signup_volume_kes
FROM experiment e
LEFT JOIN transactions t ON e.anon_user_id = t.anon_user_id
GROUP BY e."group"
ORDER BY e."group";

-- Query 6: Top 3 highest-spending users within each acquisition channel (CTE + Window DENSE_RANK)
WITH user_totals AS (
    SELECT
        u.acquisition_channel,
        u.anon_user_id,
        COUNT(t.txn_id) AS txn_count,
        ROUND(SUM(t.amount), 2) AS total_spend_kes
    FROM users u
    JOIN transactions t ON u.anon_user_id = t.anon_user_id
    GROUP BY u.acquisition_channel, u.anon_user_id
),
ranked_users AS (
    SELECT
        acquisition_channel,
        anon_user_id,
        txn_count,
        total_spend_kes,
        DENSE_RANK() OVER (PARTITION BY acquisition_channel ORDER BY total_spend_kes DESC) AS channel_rank
    FROM user_totals
)
SELECT
    acquisition_channel,
    channel_rank,
    anon_user_id,
    txn_count,
    total_spend_kes
FROM ranked_users
WHERE channel_rank <= 3
ORDER BY acquisition_channel, channel_rank;
