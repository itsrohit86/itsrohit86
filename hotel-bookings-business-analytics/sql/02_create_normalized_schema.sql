-- 1. Parent table: Customers
CREATE TABLE customers (
    customer_id           INT PRIMARY KEY,
    customer_name         VARCHAR(100) NOT NULL,
    customer_segment      VARCHAR(30)  NOT NULL,
    customer_signup_date  DATE         NOT NULL,
    customer_home_city    VARCHAR(50)  NOT NULL,
    customer_loyalty_tier VARCHAR(20)  NOT NULL DEFAULT 'None'
);

-- 2. Parent table: Properties
CREATE TABLE properties (
    property_id          INT PRIMARY KEY,
    property_name        VARCHAR(120) NOT NULL,
    property_city        VARCHAR(50)  NOT NULL,
    property_star_rating TINYINT      NOT NULL,
    property_type        VARCHAR(50)  NOT NULL,
    property_total_rooms INT          NOT NULL,
    -- Prevent duplicate property names within the same city.
    CONSTRAINT uq_property_city UNIQUE (property_name, property_city)
);

-- 3. Child table: Bookings
CREATE TABLE bookings (
    booking_id       INT PRIMARY KEY,
    customer_id      INT           NOT NULL,
    property_id      INT           NOT NULL,
    booking_date     DATE          NOT NULL,
    checkin_date     DATE          NOT NULL,
    checkout_date    DATE          NOT NULL,
    room_type        VARCHAR(50)   NOT NULL,
    num_rooms        INT           NOT NULL,
    nights           INT           NOT NULL,
    booking_channel  VARCHAR(50)   NOT NULL,
    adr              DECIMAL(10,2) NOT NULL,
    discount_amount  DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    coupon_code      VARCHAR(30)   NULL,
    total_amount     DECIMAL(10,2) NOT NULL,
    payment_method   VARCHAR(50)   NOT NULL,
    booking_status   VARCHAR(30)   NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (property_id) REFERENCES properties(property_id),
    CONSTRAINT chk_valid_stay CHECK (checkout_date > checkin_date),
    CONSTRAINT chk_positive_rooms CHECK (num_rooms > 0)
);

-- 4. Optional child table: Reviews (separates sparse review data)
CREATE TABLE reviews (
    booking_id    INT PRIMARY KEY,
    review_rating DECIMAL(3,1) NOT NULL,
    review_date   DATE         NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- Index intended to support filtering by booking status and check-in date.
CREATE INDEX idx_bookings_status_checkin
ON bookings (booking_status, checkin_date);
