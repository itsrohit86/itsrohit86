-- Section 2: Discount Erosion Case Study | MySQL 8.0+
-- Apply the assignment filters: checkout > checkin, booking_date >= signup, num_rooms > 0.

-- B1. Discount intensity by channel and platform-wide weighted benchmark.
WITH valid_bookings AS (
    SELECT b.*
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
),
completed AS (
    SELECT booking_channel, discount_amount,
           total_amount + discount_amount AS gross_revenue, total_amount
    FROM valid_bookings
    WHERE booking_status = 'Completed'
),
channel_summary AS (
    SELECT booking_channel, COUNT(*) AS completed_bookings,
           SUM(gross_revenue) AS gross_revenue,
           SUM(discount_amount) AS total_discount,
           SUM(total_amount) AS net_revenue
    FROM completed GROUP BY booking_channel
),
platform_summary AS (
    SELECT 100.0 * SUM(discount_amount) / SUM(gross_revenue)
           AS platform_discount_intensity_pct
    FROM completed
)
SELECT s.*,
       ROUND(100.0 * s.total_discount / NULLIF(s.gross_revenue,0),2) AS discount_intensity_pct,
       ROUND(100.0 * s.total_discount / NULLIF(s.gross_revenue,0)
             - p.platform_discount_intensity_pct,2) AS gap_vs_platform_pp,
       ROUND(p.platform_discount_intensity_pct,2) AS platform_discount_intensity_pct
FROM channel_summary AS s CROSS JOIN platform_summary AS p
ORDER BY discount_intensity_pct DESC;


-- B2. OTA customer segment mix compared with the platform.
WITH valid_bookings AS (
    SELECT b.booking_channel, c.customer_segment
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
),
platform_mix AS (
    SELECT customer_segment, COUNT(*) AS platform_bookings
    FROM valid_bookings GROUP BY customer_segment
),
ota_mix AS (
    SELECT customer_segment, COUNT(*) AS ota_bookings
    FROM valid_bookings WHERE booking_channel = 'OTA'
    GROUP BY customer_segment
),
totals AS (
    SELECT COUNT(*) AS platform_total,
           SUM(booking_channel = 'OTA') AS ota_total
    FROM valid_bookings
)
SELECT p.customer_segment,
       ROUND(100.0 * o.ota_bookings / t.ota_total,2) AS ota_share_pct,
       ROUND(100.0 * p.platform_bookings / t.platform_total,2) AS platform_share_pct,
       ROUND(100.0 * o.ota_bookings / t.ota_total
             - 100.0 * p.platform_bookings / t.platform_total,2) AS difference_pp
FROM platform_mix AS p
JOIN ota_mix AS o USING (customer_segment)
CROSS JOIN totals AS t
ORDER BY difference_pp DESC;


-- B3. OTA coupon versus no-coupon behaviour.
-- Cancellation denominator includes Completed, Cancelled, and No-Show.
-- Average net amount per room is calculated only on Completed bookings.
WITH valid_ota AS (
    SELECT b.*,
           CASE WHEN b.coupon_code IS NULL OR TRIM(b.coupon_code) = ''
                     OR UPPER(TRIM(b.coupon_code)) = 'NONE'
                THEN 'No Coupon' ELSE 'With Coupon' END AS coupon_group
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
      AND b.booking_channel = 'OTA'
),
all_booking_stats AS (
    SELECT coupon_group,
           COUNT(*) AS all_valid_bookings,
           SUM(booking_status = 'Completed') AS completed_bookings,
           SUM(booking_status = 'Cancelled') AS cancelled_bookings,
           SUM(booking_status = 'No-Show') AS no_show_bookings,
           ROUND(100.0 * SUM(booking_status = 'Cancelled') / COUNT(*),2)
               AS cancellation_rate_all_valid_pct
    FROM valid_ota GROUP BY coupon_group
),
completed_stats AS (
    SELECT coupon_group,
           ROUND(AVG(total_amount / NULLIF(num_rooms,0)),2)
               AS avg_net_amount_per_room_completed_inr
    FROM valid_ota
    WHERE booking_status = 'Completed'
    GROUP BY coupon_group
)
SELECT a.*, c.avg_net_amount_per_room_completed_inr
FROM all_booking_stats AS a
LEFT JOIN completed_stats AS c USING (coupon_group)
ORDER BY coupon_group;


-- B4 support: discount depth by OTA coupon code on Completed bookings.
WITH valid_ota_coupon AS (
    SELECT b.*
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
      AND b.booking_channel = 'OTA'
      AND b.booking_status = 'Completed'
      AND b.coupon_code IS NOT NULL
      AND TRIM(b.coupon_code) <> ''
      AND UPPER(TRIM(b.coupon_code)) <> 'NONE'
)
SELECT coupon_code, COUNT(*) AS completed_bookings,
       ROUND(SUM(discount_amount),2) AS total_discount_inr,
       ROUND(SUM(total_amount + discount_amount),2) AS gross_coupon_revenue_inr,
       ROUND(100.0 * SUM(discount_amount)
             / NULLIF(SUM(total_amount + discount_amount),0),2) AS discount_depth_pct
FROM valid_ota_coupon
GROUP BY coupon_code
ORDER BY discount_depth_pct DESC;


-- B2 continued: compare OTA versus platform mix for loyalty tier and home city.
-- This uses all valid booking statuses, consistently with the customer-mix
-- comparison in the submitted assessment (not just Completed bookings).

WITH valid_bookings AS (
    SELECT b.booking_channel, c.customer_loyalty_tier
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
)
SELECT
    customer_loyalty_tier AS dimension_value,
    ROUND(
        100.0 * SUM(booking_channel = 'OTA')
        / SUM(SUM(booking_channel = 'OTA')) OVER (),
        2
    ) AS ota_share_pct,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)
        AS platform_share_pct
FROM valid_bookings
GROUP BY customer_loyalty_tier
ORDER BY dimension_value;


WITH valid_bookings AS (
    SELECT b.booking_channel, c.customer_home_city
    FROM hotel_bookings AS b
    JOIN customers AS c ON c.customer_id = b.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
)
SELECT
    customer_home_city AS dimension_value,
    ROUND(
        100.0 * SUM(booking_channel = 'OTA')
        / SUM(SUM(booking_channel = 'OTA')) OVER (),
        2
    ) AS ota_share_pct,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)
        AS platform_share_pct
FROM valid_bookings
GROUP BY customer_home_city
ORDER BY dimension_value;


-- B4 supporting leading indicator: weekly completed OTA Individual bookings.
-- Compare each week with a trailing 8-week baseline during a controlled test.
SELECT
    YEARWEEK(checkin_date, 3) AS iso_year_week,
    COUNT(*) AS completed_ota_individual_bookings,
    SUM(total_amount) AS realized_revenue_inr
FROM hotel_bookings AS b
JOIN customers AS c ON c.customer_id = b.customer_id
WHERE b.checkout_date > b.checkin_date
  AND b.booking_date >= c.customer_signup_date
  AND b.num_rooms > 0
  AND b.booking_status = 'Completed'
  AND b.booking_channel = 'OTA'
  AND c.customer_segment = 'Individual'
GROUP BY YEARWEEK(checkin_date, 3)
ORDER BY iso_year_week;
