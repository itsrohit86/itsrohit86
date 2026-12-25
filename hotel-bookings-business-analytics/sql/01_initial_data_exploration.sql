-- Initial exploration of the source hotel_bookings table

SELECT *
FROM hotel_bookings;

-- Identify property names that appear in more than one city.
SELECT
    property_name,
    COUNT(DISTINCT property_city) AS city_count,
    GROUP_CONCAT(DISTINCT property_city) AS cities
FROM hotel_bookings
GROUP BY property_name
HAVING COUNT(DISTINCT property_city) > 1;

-- Compare actual coupon bookings with missing or placeholder coupon values.
SELECT
    COUNT(*) AS total_bookings,
    SUM(
        CASE
            WHEN coupon_code IS NOT NULL
             AND TRIM(coupon_code) <> ''
             AND UPPER(coupon_code) <> 'NONE'
            THEN 1 ELSE 0
        END
    ) AS real_coupon_bookings,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN coupon_code IS NOT NULL
                 AND TRIM(coupon_code) <> ''
                 AND UPPER(coupon_code) <> 'NONE'
                THEN 1 ELSE 0
            END
        ) / COUNT(*), 2
    ) AS real_coupon_pct,
    SUM(
        CASE
            WHEN coupon_code IS NULL
              OR TRIM(coupon_code) = ''
              OR UPPER(coupon_code) = 'NONE'
            THEN 1 ELSE 0
        END
    ) AS missing_coupon_bookings,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN coupon_code IS NULL
                  OR TRIM(coupon_code) = ''
                  OR UPPER(coupon_code) = 'NONE'
                THEN 1 ELSE 0
            END
        ) / COUNT(*), 2
    ) AS missing_coupon_pct
FROM hotel_bookings;

-- Inspect cancelled bookings that still contain a review rating.
SELECT *
FROM hotel_bookings
WHERE booking_status = 'Cancelled'
  AND review_rating IS NOT NULL;
