-- Hotel Bookings Business Analytics | MySQL 8.0+
-- Section 1: data-quality checks on the denormalized source table.

-- B1. Property names occurring in more than one city.
-- Property names are not global identifiers; use property_id for joins.
SELECT
    property_name,
    COUNT(DISTINCT property_city) AS city_count,
    GROUP_CONCAT(DISTINCT property_city ORDER BY property_city) AS cities
FROM hotel_bookings
GROUP BY property_name
HAVING COUNT(DISTINCT property_city) > 1;

-- B2. Two no-coupon encodings: blank text and literal 'NONE'.
SELECT
    COUNT(*) AS total_bookings,
    SUM(CASE
        WHEN coupon_code IS NOT NULL
         AND TRIM(coupon_code) <> ''
         AND UPPER(TRIM(coupon_code)) <> 'NONE'
        THEN 1 ELSE 0 END) AS real_coupon_bookings,
    ROUND(100.0 * SUM(CASE
        WHEN coupon_code IS NOT NULL
         AND TRIM(coupon_code) <> ''
         AND UPPER(TRIM(coupon_code)) <> 'NONE'
        THEN 1 ELSE 0 END) / COUNT(*), 2) AS real_coupon_pct,
    SUM(CASE
        WHEN coupon_code IS NULL
          OR TRIM(coupon_code) = ''
          OR UPPER(TRIM(coupon_code)) = 'NONE'
        THEN 1 ELSE 0 END) AS no_coupon_bookings
FROM hotel_bookings;

-- B3. Count impossible reviews attached to cancelled bookings.
SELECT COUNT(review_rating) AS cancelled_bookings_with_review
FROM hotel_bookings
WHERE booking_status = 'Cancelled'
  AND review_rating IS NOT NULL
  AND TRIM(CAST(review_rating AS CHAR)) <> '';

-- Integrity filters defined in the assessment.
SELECT COUNT(*) AS invalid_stay_dates
FROM hotel_bookings
WHERE checkout_date <= checkin_date;

SELECT COUNT(*) AS booking_before_signup
FROM hotel_bookings
WHERE booking_date < customer_signup_date;

SELECT COUNT(*) AS nonpositive_room_count
FROM hotel_bookings
WHERE num_rooms <= 0;

-- Review-scale footnote: Corporate uses 1-10, Individual and Group use 1-5.
-- Normalize or report separately before comparing average review ratings.
