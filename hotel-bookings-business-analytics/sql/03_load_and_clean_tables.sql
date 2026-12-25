-- Load unique customers
INSERT INTO customers (
    customer_id,
    customer_name,
    customer_segment,
    customer_signup_date,
    customer_home_city,
    customer_loyalty_tier
)
SELECT DISTINCT
    customer_id,
    customer_name,
    customer_segment,
    customer_signup_date,
    customer_home_city,
    COALESCE(NULLIF(TRIM(customer_loyalty_tier), ''), 'None')
FROM hotel_bookings;

-- Load unique properties
INSERT INTO properties (
    property_id,
    property_name,
    property_city,
    property_star_rating,
    property_type,
    property_total_rooms
)
SELECT DISTINCT
    property_id,
    property_name,
    property_city,
    property_star_rating,
    property_type,
    property_total_rooms
FROM hotel_bookings;

-- Load valid bookings only:
-- 1. Checkout date must be after check-in date.
-- 2. Booking date must be on/after customer signup date.
-- 3. Room count must be positive.
INSERT INTO bookings (
    booking_id,
    customer_id,
    property_id,
    booking_date,
    checkin_date,
    checkout_date,
    room_type,
    num_rooms,
    nights,
    booking_channel,
    adr,
    discount_amount,
    coupon_code,
    total_amount,
    payment_method,
    booking_status
)
SELECT
    booking_id,
    customer_id,
    property_id,
    booking_date,
    checkin_date,
    checkout_date,
    room_type,
    num_rooms,
    nights,
    booking_channel,
    adr,
    discount_amount,
    CASE
        WHEN coupon_code IS NULL
          OR TRIM(coupon_code) = ''
          OR UPPER(TRIM(coupon_code)) = 'NONE'
        THEN NULL
        ELSE TRIM(coupon_code)
    END AS coupon_code,
    total_amount,
    payment_method,
    booking_status
FROM hotel_bookings
WHERE checkout_date > checkin_date
  AND booking_date >= customer_signup_date
  AND num_rooms > 0;

-- Load review records linked to bookings that passed the booking filters.
INSERT INTO reviews (booking_id, review_rating, review_date)
SELECT
    source.booking_id,
    CAST(source.review_rating AS DECIMAL(3,1)),
    source.review_date
FROM hotel_bookings AS source
INNER JOIN bookings AS loaded
    ON source.booking_id = loaded.booking_id
WHERE source.booking_status <> 'Cancelled'
  AND source.review_rating IS NOT NULL
  AND TRIM(source.review_rating) <> '';
