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
