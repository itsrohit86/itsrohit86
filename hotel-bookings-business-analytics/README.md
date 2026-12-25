# Hotel Bookings Business Analytics

> **Portfolio project | SQL + Power BI | In Progress**

A business analytics project using hotel booking data to explore booking quality, customer and property dimensions, booking-channel performance, discounts, coupon usage, cancellation patterns, and realized revenue.

## Project Objectives

- Explore the booking source table and identify data-quality issues.
- Design a normalized analytics schema for customers, properties, bookings, and reviews.
- Load dimension and fact-style tables while applying documented cleaning rules.
- Answer booking and revenue questions using SQL.
- Present booking-channel, discount, customer-segment, and coupon comparisons in Power BI.

## Tools & Technologies

- **SQL:** MySQL-oriented syntax (including `DATE_FORMAT`, `YEAR`, `GROUP_CONCAT`, and `TINYINT`)
- **Power BI:** Report pages, visual comparisons, and KPI measures
- **Python / pandas:** Referenced in the accompanying AI-use and verification note for a later analysis section; the related script is not included in this first upload.

## Repository Structure

```
hotel-bookings-business-analytics/
├── README.md
├── sql/
│   ├── 01_initial_data_exploration.sql
│   ├── 02_create_normalized_schema.sql
│   ├── 03_load_and_clean_tables.sql
│   └── 04_business_questions.sql
├── powerbi/
│   └── REPORT_OVERVIEW.md
└── docs/
    └── AI_USAGE_AND_VERIFICATION.md
```

## Data Model

The SQL schema defines four tables:

| Table | Purpose |
|---|---|
| `customers` | Customer attributes such as segment, signup date, home city, and loyalty tier |
| `properties` | Property attributes including city, star rating, type, and total rooms |
| `bookings` | Booking dates, room details, channel, pricing, coupon, payment, and status |
| `reviews` | Optional review ratings and dates linked to bookings |

The schema uses primary keys, foreign keys, a unique property-name/city constraint, check constraints for valid stay dates and positive room counts, and an index on booking status and check-in date.

## Data Preparation Covered

The load script:
- Loads distinct customer and property records.
- Normalizes blank or missing loyalty tiers to `None`.
- Converts blank or placeholder coupon values such as `NONE` to SQL `NULL`.
- Loads bookings only when checkout is after check-in, booking date is on/after customer signup, and room count is positive.
- Loads non-empty review ratings for bookings that are not cancelled.

## SQL Analysis Included

### Initial exploration
- Check property names appearing across multiple cities.
- Measure actual coupon usage versus missing/placeholder coupon values.
- Inspect cancelled bookings that have a review rating.

### Business questions
- Find the top room type by realized revenue within each property type for completed bookings, using `DENSE_RANK()`.
- Calculate 2024 monthly realized revenue and a cumulative running total using a CTE and a window function.

## Power BI Report Coverage

The provided Power BI report definition includes five report pages covering:
- Discount intensity by booking channel for completed bookings.
- Booking-channel summary metrics: completed bookings, gross revenue, discounts, net revenue, and discount intensity.
- OTA share versus platform share by customer home city, loyalty tier, and customer segment.
- Completed and cancelled booking counts, cancellation rate, and average net amount per room by coupon validation.
- OTA coupon versus no-coupon comparisons for cancellation rate and average net amount per room.

See [Power BI report overview](./powerbi/REPORT_OVERVIEW.md).

## Current Scope & Next Additions

This is the **first upload batch** and the project remains in progress. Additional SQL, Python, Power BI, screenshots, source-data documentation, and findings can be added as they are supplied and reviewed.

The SQL files and documentation in this repository reflect the files currently received. No source dataset or validated KPI output is included in this upload, so this README does not claim specific booking volumes, revenue values, or business conclusions.

## Data Privacy

The Power BI file includes customer-related fields such as customer name and home city. The `.pbix` file is intentionally not included in this public upload until the source data is confirmed to be synthetic or safely anonymized. Do not publish raw customer-identifying records.

## AI Use & Verification

The accompanying note transparently describes where an AI assistant was used to scaffold parts of a later Python section and what was independently checked and corrected. See [AI usage and verification](./docs/AI_USAGE_AND_VERIFICATION.md).

## Project Status

<badge>In Progress</badge>

The first SQL and documentation files are published. More project components will be added as they become available, and query logic/results should be validated before presenting them as final business findings.
