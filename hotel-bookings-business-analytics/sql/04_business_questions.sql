-- B-Q1: Top room type per property type (completed bookings)

WITH room_revenue AS (
    SELECT
        p.property_type,
        b.room_type,
        COUNT(b.booking_id) AS completed_bookings,
        ROUND(SUM(b.total_amount), 2) AS realized_revenue,
        DENSE_RANK() OVER (
            PARTITION BY p.property_type
            ORDER BY SUM(b.total_amount) DESC
        ) AS rnk
    FROM bookings AS b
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
FROM room_revenue
WHERE rnk = 1
ORDER BY property_type;


-- B-Q2: 2024 monthly realized revenue and running total

WITH monthly_rev AS (
    SELECT
        DATE_FORMAT(checkin_date, '%Y-%m') AS revenue_month,
        COUNT(booking_id) AS completed_bookings,
        ROUND(SUM(total_amount), 2) AS monthly_revenue
    FROM bookings
    WHERE booking_status = 'Completed'
      AND YEAR(checkin_date) = 2024
    GROUP BY DATE_FORMAT(checkin_date, '%Y-%m')
)
SELECT
    revenue_month,
    completed_bookings,
    monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (ORDER BY revenue_month),
        2
    ) AS running_total
FROM monthly_rev
ORDER BY revenue_month;
