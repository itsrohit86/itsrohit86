-- Section 3 SQL Challenge | MySQL 8.0+
-- B-Q1: room type with the MOST Completed bookings per property type.
-- The original submission ranked by SUM(total_amount), which answered
-- highest revenue rather than highest booking count.

WITH valid_bookings AS (
    SELECT b.*
    FROM bookings AS b
    JOIN customers AS c
        ON b.customer_id = c.customer_id
    WHERE b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
),
room_type_volume AS (
    SELECT
        p.property_type,
        b.room_type,
        COUNT(b.booking_id) AS completed_bookings,
        ROUND(SUM(b.total_amount), 2) AS realized_revenue,
        DENSE_RANK() OVER (
            PARTITION BY p.property_type
            ORDER BY COUNT(b.booking_id) DESC
        ) AS booking_rank
    FROM valid_bookings AS b
    JOIN properties AS p
        ON b.property_id = p.property_id
    WHERE b.booking_status = 'Completed'
    GROUP BY p.property_type, b.room_type
)
SELECT
    property_type,
    room_type,
    completed_bookings,
    realized_revenue
FROM room_type_volume
WHERE booking_rank = 1
ORDER BY property_type;

-- DENSE_RANK preserves ties: multiple room types with equal top counts
-- receive rank 1. ROW_NUMBER would force one winner; RANK leaves gaps
-- after ties, while DENSE_RANK uses consecutive rank values.


-- B-Q2: 2024 monthly realized revenue and running cumulative total.
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(b.checkin_date, '%Y-%m') AS revenue_month,
        COUNT(b.booking_id) AS completed_bookings,
        ROUND(SUM(b.total_amount), 2) AS monthly_revenue
    FROM bookings AS b
    JOIN customers AS c
        ON b.customer_id = c.customer_id
    WHERE b.booking_status = 'Completed'
      AND b.checkin_date >= '2024-01-01'
      AND b.checkin_date < '2025-01-01'
      AND b.checkout_date > b.checkin_date
      AND b.booking_date >= c.customer_signup_date
      AND b.num_rooms > 0
    GROUP BY DATE_FORMAT(b.checkin_date, '%Y-%m')
)
SELECT
    revenue_month,
    completed_bookings,
    monthly_revenue,
    ROUND(SUM(monthly_revenue) OVER (ORDER BY revenue_month), 2)
        AS cumulative_revenue
FROM monthly_revenue
ORDER BY revenue_month;
