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
