WITH funnel_stages AS (
    SELECT
        COUNT(DISTINCT CASE WHEN event_type = 'page_view'      THEN user_id END) AS stage_1_views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart'    THEN user_id END) AS stage_2_cart,
        COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
        COUNT(DISTINCT CASE WHEN event_type = 'payment_info'   THEN user_id END) AS stage_4_payment,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase'       THEN user_id END) AS stage_5_purchase
    FROM user_events
)
SELECT
    stage_1_views,
    stage_2_cart,
    CAST(100.0 * stage_2_cart / NULLIF(stage_1_views, 0) AS DECIMAL(10, 2)) AS view_to_cart_rate,
    stage_3_checkout,
    CAST(100.0 * stage_3_checkout / NULLIF(stage_2_cart, 0) AS DECIMAL(10, 2)) AS cart_to_checkout_rate,
    stage_4_payment,
    CAST(100.0 * stage_4_payment / NULLIF(stage_3_checkout, 0) AS DECIMAL(10, 2)) AS checkout_to_payment_rate,
    stage_5_purchase,
    CAST(100.0 * stage_5_purchase / NULLIF(stage_4_payment, 0) AS DECIMAL(10, 2)) AS payment_to_purchase_rate,
    CAST(100.0 * stage_5_purchase / NULLIF(stage_1_views, 0) AS DECIMAL(10, 2)) AS overall_conversion_rate
FROM funnel_stages;
