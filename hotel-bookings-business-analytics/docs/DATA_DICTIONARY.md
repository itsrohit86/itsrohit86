# Data Dictionary

The supplied source CSV contains 28 columns.

| Column | Description |
|---|---|
| booking_id | Unique booking identifier |
| customer_id | Customer identifier |
| customer_name | Customer name (raw values are not published) |
| customer_segment | Individual, Group, or Corporate |
| customer_signup_date | Customer account signup date |
| customer_home_city | Customer home city |
| customer_loyalty_tier | None, Silver, Gold, or Platinum; literal None is valid |
| property_id | Property identifier |
| property_name | Property name; may repeat across cities |
| property_city | Property location |
| property_star_rating | Property star rating |
| property_type | Budget, Mid-Range, Luxury, or Premium |
| property_total_rooms | Total rooms at property |
| booking_date | Booking creation date |
| checkin_date | Check-in date |
| checkout_date | Check-out date |
| room_type | Booked room type |
| num_rooms | Number of rooms booked |
| nights | Stay duration |
| booking_channel | Direct Website, OTA, Travel Agent, or Corporate Portal |
| adr | Average daily rate |
| discount_amount | Discount applied |
| coupon_code | Blank and NONE both encode no coupon |
| total_amount | Net booking amount; intended formula is ADR × nights × rooms less discount |
| payment_method | Payment method |
| booking_status | Completed, Cancelled, or No-Show |
| review_rating | Review value; scale varies by customer segment |
| review_date | Review date; blank when no review is supplied |

The source CSV is not included in the public repository because it contains customer-level attributes. Only aggregate findings and schema documentation are published.
