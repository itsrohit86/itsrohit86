# Hotel Bookings Business Analytics

> **Business Analytics Case Study | SQL + Power BI + Python | In Progress**

![Hotel bookings project overview](./assets/hotel-bookings-project-overview.png)

A business-focused case study built from a 12,000-row hotel-booking dataset. It combines data-quality checks, normalized schema design, ETL, discount analysis, customer-mix analysis, Power BI reporting, and a Python API mini-project.

## Executive Summary

The project addresses two commercial questions:

1. Where is discount intensity concentrated across booking channels, and do OTA coupons appear to improve booking behaviour?
2. How does a check-in within ±2 days of an Indian public holiday relate to booking value, stay length, and cancellations?

The assessment validity rules retain **11,661 of 12,000 bookings**. The row-level source CSV and PBIX are intentionally excluded from this public repository while customer-level data remains in the files.

## Key Results

| Metric | Recalculated finding |
|---|---:|
| Source bookings | 12,000 |
| Valid bookings after data-quality filters | 11,661 |
| Platform-wide discount intensity | 5.34% |
| OTA discount intensity | 7.31% |
| OTA gap above platform average | +1.97 percentage points |
| Holiday-proximity bookings | 2,653 (22.75%) |
| Average completed booking value near holidays | 5.38% lower than ordinary dates |
| OTA coupon group average net amount per room | 13.1% lower than no-coupon group |

These are descriptive comparisons, not causal estimates. Definitions and data filters are documented in the findings and quality-review notes.

## Visual Findings

### Discount intensity by booking channel
![Discount intensity](./assets/channel_discount_intensity.png)

### OTA coupon behaviour
![OTA cancellation rate](./assets/ota_cancellation_rate.png)

![OTA average net amount per room](./assets/ota_net_per_room.png)

### Customer mix and holiday proximity
![OTA customer mix](./assets/ota_customer_segment_mix.png)

![Holiday booking value](./assets/holiday_booking_value.png)

![Holiday cancellation rate](./assets/holiday_cancellation_rate.png)

## Workflow

1. **Explore and validate:** profile keys, dates, coupon encodings, cancelled reviews, and rating-scale quirks.
2. **Model:** normalize customers, properties, bookings, and reviews.
3. **Load and clean:** apply stay-date, signup-date, positive-room, and coupon-normalization rules.
4. **Analyze:** use SQL joins, aggregations, CTEs, and window functions to study discount erosion and customer mix.
5. **Enrich:** call Nager.Date from Python, tag holiday-proximity check-ins, and compare the two booking groups.

## Repository Structure

- `sql/` — data-quality checks, schema, ETL, Section 3 queries, and discount case queries.
- `python/` — holiday tagger, requirements, and run instructions.
- `powerbi/` — submitted Power BI report layout and publication notes.
- `results/` — aggregate-only result tables; no row-level customer records.
- `assets/` — PNG project overview and result charts.
- `docs/` — data dictionary, findings, recommendations, quality review, and AI-use note.

## SQL Skills

Data-quality checks, relational schema design, primary/foreign keys, constraints, indexing, INSERT...SELECT ETL, NULL normalization, joins, GROUP BY, conditional aggregation, CASE, CTEs, DENSE_RANK, and running totals with SUM() OVER.

## Python Skills

Requests API calls with timeout/error handling, fallback data, explicit DD-MM-YYYY parsing, pandas cleaning, calendar-window feature engineering, grouped summaries, and aggregate CSV output.

## Run the Holiday Tagger

```bash
pip install -r python/requirements.txt
# Place your authorized source CSV at data/hotel_bookings.csv
python python/holiday_tagger.py
```

For an offline reproduction using the assignment fallback dates:

```bash
python python/holiday_tagger.py --offline
```

The script exports only an aggregate summary; it does not write row-level customer records.

## Important Corrections Made During Review

- **Section 3 B-Q1:** the submitted query ranked by realized revenue, but the prompt asks for the most Completed bookings. The corrected query ranks by COUNT(booking_id). Standard is the top room type across all four property categories after cleaning.
- **Section 2 B3:** the submitted chart, table, and written finding used different cancellation-rate denominators. This repository standardizes the rate as Cancelled / all valid OTA bookings, including No-Show: 22.06% without coupon vs. 21.89% with coupon.
- **Section 2 B1:** the written finding omitted the platform benchmark. Platform intensity is 5.34%; OTA is +1.97 pp above it.
- **Section 2 B4:** ₹32.54 lakh is a modeled discount-spend scenario under a 15% volume-attrition assumption, not proven net margin recovery.

See [Quality Review and Fixes](./docs/QUALITY_REVIEW_AND_FIXES.md).

## Privacy and Limitations

- The original CSV contains customer names and customer-level attributes; it is not published here.
- The PBIX contains customer-level fields such as customer name and home city. It is held back until the embedded model is anonymized and B3 measures are reconciled.
- Nager.Date coverage is not exhaustive for every local/state or lunar-calendar observance. The v3 API used for the assessment is scheduled to reach end of life on 31 January 2027; a future maintenance update should migrate to v4.
- Holiday proximity is a descriptive ±2-day check-in rule, not a causal measure of holiday demand.
- The source covers 2024 only; results should not be generalized to later years without validation.

## Author

**Rohit Jaiswal** · Data Analyst Portfolio

[GitHub Profile](https://github.com/itsrohit86) · [LinkedIn](https://www.linkedin.com/in/rohit-j-34a394224/)
