SELECT TOP 1000 * FROM user_events;


-- define sales funnel and the different stages

WITH funnel_stages AS (
    SELECT
        COUNT(DISTINCT CASE WHEN event_type = 'page_view'      THEN user_id END) AS stage_1_views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart'    THEN user_id END) AS stage_2_cart,
        COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
        COUNT(DISTINCT CASE WHEN event_type = 'payment_info'   THEN user_id END) AS stage_4_payment,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase'       THEN user_id END) AS stage_5_purchase
    FROM user_events
)
SELECT * FROM funnel_stages;


--- conversion rates through the funnel  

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

--- funnel by source 

WITH source_funnel AS (
    SELECT
        traffic_source,
        COUNT(DISTINCT CASE WHEN event_type = 'page_view'   THEN user_id END) AS views,
        COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS carts,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase'    THEN user_id END) AS purchases
    FROM user_events
    GROUP BY traffic_source
)
SELECT
    traffic_source,
    views,
    carts,
    purchases,
    CAST(100.0 * carts / NULLIF(views, 0) AS DECIMAL(10, 2))     AS cart_conversion_rate,
    CAST(100.0 * purchases / NULLIF(views, 0) AS DECIMAL(10, 2)) AS purchase_conversion_rate,
    CAST(100.0 * purchases / NULLIF(carts, 0) AS DECIMAL(10, 2)) AS cart_to_purchase_conversion_rate
FROM source_funnel
ORDER BY purchases DESC;


--- time to conversion analysis

WITH user_journey AS (
    SELECT
        user_id,
        MIN(CASE WHEN event_type = 'page_view'   THEN event_date END) AS view_time,
        MIN(CASE WHEN event_type = 'add_to_cart' THEN event_date END) AS cart_time,
        MIN(CASE WHEN event_type = 'purchase'    THEN event_date END) AS purchase_time
    FROM user_events
    GROUP BY user_id
)
SELECT
    COUNT(*) AS converted_users,
    AVG(DATEDIFF(MINUTE, view_time, cart_time))     AS avg_view_to_cart_minutes,
    AVG(DATEDIFF(MINUTE, cart_time, purchase_time)) AS avg_cart_to_purchase_minutes,
    AVG(DATEDIFF(MINUTE, view_time, purchase_time)) AS avg_total_journey_minutes
FROM user_journey
WHERE purchase_time IS NOT NULL;


--- revenue funnel analysis

WITH funnel_revenue AS (
    SELECT
        COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS total_visitors,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase'  THEN user_id END) AS total_buyers,
        SUM(CASE WHEN event_type = 'purchase' THEN amount END)              AS total_revenue,
        COUNT(CASE WHEN event_type = 'purchase' THEN 1 END)                 AS total_orders
    FROM user_events
)
SELECT
    total_visitors,
    total_buyers,
    total_orders,
    total_revenue,
    total_revenue / NULLIF(total_orders, 0)   AS avg_order_value,
    total_revenue / NULLIF(total_buyers, 0)   AS revenue_per_buyer,
    total_revenue / NULLIF(total_visitors, 0) AS revenue_per_visitor
FROM funnel_revenue;
