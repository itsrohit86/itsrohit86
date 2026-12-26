# Hotel Bookings Business Analytics

> **Business Analytics Case Study | SQL + Power BI + Python | In Progress**

![Hotel Bookings Business Analytics overview](./assets/project-overview.svg)

A recruiter-facing case study built from a 12,000-row hotel booking dataset. The project combines data-quality checks, normalized data modelling, SQL ETL, a discount-erosion investigation, OTA coupon analysis, Power BI reporting, and a Python public-API mini-project.

## Executive Summary

The analysis answers two business questions:

1. **Discount efficiency:** Where is discount intensity concentrated by channel, and do OTA coupons improve booking behaviour enough to justify the discount?
2. **Holiday proximity:** How do bookings with check-ins within two days of a listed Indian public holiday compare with ordinary dates?

The assessment's data-quality filters retain **11,661 of 12,000 bookings**. All published results are aggregate-only. The raw CSV and PBIX are deliberately excluded because they contain customer-level fields.

**Want the full process?** Read the [Step-by-Step Project Walkthrough](./docs/PROJECT_WALKTHROUGH.md) for the complete workflow: data profiling, Power Query M, DAX measures, report design, 3NF modelling, SQL ETL, window functions, Python API integration, validation, and limitations.

## Key Findings

| Area | Result |
|---|---:|
| Source records | 12,000 |
| Valid records after quality filters | 11,661 |
| Platform-wide discount intensity | 5.34% |
| OTA discount intensity | 7.31% |
| OTA above platform average | +1.97 percentage points |
| Holiday-proximity check-ins | 2,653 (22.75%) |
| Holiday-proximity average completed booking value | 5.38% lower |
| OTA coupon average net amount per room | 13.1% lower than no-coupon |

![Analytical findings](./assets/analytical-findings.svg)

These are descriptive comparisons. They do not establish that coupons or holidays caused the observed differences.

## 1. Data Quality and Preparation

The original table contains 12,000 bookings and denormalized customer and property attributes. The assessment specifies important data quirks; the project handles them explicitly.

- **Invalid stays:** exclude records where checkout is on or before check-in.
- **Temporal integrity:** exclude bookings created before the customer's signup date.
- **Invalid room quantity:** exclude rows with zero or negative rooms.
- **Property identity:** property names can repeat across cities, so joins use `property_id`, not property name.
- **Coupon encoding:** blank text and literal `NONE` both mean no coupon; the load script normalizes these to SQL `NULL`.
- **Loyalty tier:** literal `None` is a valid tier value and must not be auto-converted to a missing value by pandas.
- **Cancelled reviews:** 50 cancelled bookings contain a review value and are flagged as impossible.
- **Review scale:** Corporate ratings use a 1–10 scale while Individual and Group use 1–5; cross-segment averages require normalization.
- **Realized revenue:** only `Completed` bookings count as realized revenue; cancelled and no-show values are not realized.

After applying the validity rules, 339 unique rows are excluded and 11,661 remain. See [Data Dictionary](./docs/DATA_DICTIONARY.md) and [Key Findings](./docs/KEY_FINDINGS.md).

## 2. Discount Erosion Case Study

### Channel discount intensity

Discount intensity is calculated as:

`SUM(discount_amount) / SUM(total_amount + discount_amount)`

The analysis uses Completed bookings after the data-quality filters. In Power BI, Power Query M enforces the validity rules and standardizes Coupon_Status before DAX measures are evaluated.

| Booking channel | Discount intensity |
|---|---:|
| Corporate Portal | 4.16% |
| Direct Website | 4.37% |
| Travel Agent | 4.45% |
| OTA | **7.31%** |
| **Platform weighted average** | **5.34%** |

OTA is 1.97 percentage points above the platform average and accounts for approximately ₹76.56 lakh in realized discounts on completed OTA coupon bookings.

### What is different about OTA customers?

The OTA booking mix over-indexes on Individual customers (+8.03 pp) and under-indexes on Corporate customers (-10.06 pp) relative to the platform. Customer-home-city and loyalty-tier shares are much closer to platform mix.

### Do OTA coupons improve booking behaviour?

Using one consistent denominator, cancellation rate is Cancelled bookings divided by all valid OTA bookings, including No-Show.

| Metric | No coupon | With coupon |
|---|---:|---:|
| Valid OTA bookings | 2,734 | 1,398 |
| Completed bookings | 2,048 | 1,054 |
| Cancellation rate (all valid bookings) | 22.06% | 21.89% |
| Average net amount per room (Completed) | ₹23,126 | ₹20,096 |

The cancellation-rate difference is only 0.17 percentage points. The coupon group has a 13.1% lower average net amount per room. This is an observed association, not proof that coupons caused lower value.

### Recommendation scenario

A controlled test could cap OTA coupon depth at 10%, shift selected high-value offers to the Direct Website, and retain a smaller welcome offer only for eligible first-time guests.

At flat volume, cutting discount depth roughly in half implies about **₹38.28 lakh** in gross discount-spend savings. Applying the submitted 15% coupon-booking attrition assumption gives **₹32.54 lakh** in modelled discount-spend savings. These figures are not net margin recovery: channel commission, service costs, lost bookings, and channel migration are not fully modelled in the source data.

Suggested guardrail: monitor weekly Completed OTA Individual booking volume against a trailing eight-week baseline. Pause the pullback if volume falls more than 15% for two consecutive weeks without an offsetting increase in Direct Website bookings.

Full analysis and caveats: [Recommendations](./docs/RECOMMENDATIONS.md) and [Quality Review](./docs/QUALITY_REVIEW_AND_FIXES.md).

## 3. SQL Challenge

The project includes a normalized model for `customers`, `properties`, `bookings`, and `reviews`, with primary and foreign keys, constraints, and a justified index.

**B-Q1 correction:** The assessment asks for the room type with the highest number of Completed bookings per property type. The originally submitted query ranked by revenue, which answered a different question. The corrected query ranks by `COUNT(booking_id)` using `DENSE_RANK()`. Standard is the top room type in all four property types:

| Property type | Top room type | Completed bookings |
|---|---|---:|
| Budget | Standard | 1,437 |
| Luxury | Standard | 520 |
| Mid-Range | Standard | 1,745 |
| Premium | Standard | 795 |

**B-Q2:** Monthly realized revenue is calculated for 2024 using a CTE and a running `SUM() OVER (ORDER BY month)`. Full-year cumulative realized revenue is **₹288,217,392.61 (₹28.82 crore)** across 9,076 Completed bookings.

## 4. Python Holiday-Proximity Demand Tagger

The Python script calls the Nager.Date public-holiday API for India in 2024, uses a fallback list if the API is unavailable, validates source rows, and tags check-ins within ±2 calendar days of a listed holiday.

| Measure | Holiday proximity | Ordinary |
|---|---:|---:|
| Valid bookings | 2,653 | 9,008 |
| Cancellation rate (all valid statuses) | 19.79% | 18.97% |
| Average completed booking value | ₹30,418.97 | ₹32,147.33 |
| Average completed ADR | ₹7,639.25 | ₹8,182.52 |
| Average completed stay | 2.85 nights | 2.86 nights |

The analysis finds lower average booking value and ADR near the listed holiday dates, with a slightly higher cancellation rate and nearly identical stay length. These are descriptive associations, not causal effects.

Run instructions are in [Python README](./python/README.md). The script exports aggregate results only; it does not write customer-level rows.

> **API maintenance note:** The assignment specifies the Nager.Date v3 endpoint. Its published retirement date is 31 January 2027, so the script should be migrated to v4 before that date. See the [Nager.Date API documentation](https://date.nager.at/swagger/index.html) and [v4 migration examples](https://github.com/nager/Nager.Date/blob/main/doc/examples/rest-api.md).

## Step-by-Step Methodology

The implementation is documented in the [complete project walkthrough](./docs/PROJECT_WALKTHROUGH.md). It explains what was done and how each tool was used, including:

1. **Profile:** 12,000 rows, 28 columns, entity resolution, encoding issues, invalid reviews, and quality filters.
2. **Power Query:** explicit type casting, an `Is_Valid` Boolean column, and normalized `Coupon_Status`.
3. **DAX:** Completed-only financials, discount intensity, OTA/platform share, cancellation rate, and average net amount per room.
4. **Visuals:** channel discount landscape, customer-mix tables, and OTA coupon comparison.
5. **SQL:** normalized parent/child tables, constraints, index, parent-first ETL, CTEs, and window functions.
6. **Python:** public-holiday API, fallback handling, pandas validation, holiday-proximity feature, and aggregate comparisons.

## Repository Structure

```text
hotel-bookings-business-analytics/
├── README.md
├── assets/
│   ├── project-overview.svg
│   └── analytical-findings.svg
├── data/
│   └── README.md
├── docs/
│   ├── ASSESSMENT_CROSSWALK.md
│   ├── AI_USAGE_AND_VERIFICATION.md
│   ├── DATA_DICTIONARY.md
│   ├── KEY_FINDINGS.md
│   ├── PROJECT_WALKTHROUGH.md
│   ├── QUALITY_REVIEW_AND_FIXES.md
│   └── RECOMMENDATIONS.md
├── powerbi/
│   └── REPORT_OVERVIEW.md
├── python/
│   ├── holiday_tagger.py
│   ├── requirements.txt
│   └── README.md
├── results/
│   ├── data_quality_summary.csv
│   ├── channel_discount_intensity.csv
│   ├── ota_coupon_comparison.csv
│   ├── ota_coupon_code_performance.csv
│   ├── ota_customer_segment_mix.csv
│   ├── ota_customer_loyalty_mix.csv
│   ├── ota_customer_city_mix.csv
│   ├── holiday_proximity_summary.csv
│   ├── monthly_realized_revenue_2024.csv
│   └── top_room_type_by_property_type.csv
└── sql/
    ├── 01_initial_data_exploration.sql
    ├── 02_create_normalized_schema.sql
    ├── 03_load_and_clean_tables.sql
    ├── 04_business_questions.sql
    └── 05_section2_discount_case.sql
```

## How to Run

Requires MySQL 8.0+ for the SQL syntax in this project.

For the Python mini-project:

```bash
pip install -r python/requirements.txt
python python/holiday_tagger.py --input /path/to/your/authorized/hotel_bookings.csv
```

For a reproducible run using the assessment fallback holiday list:

```bash
python python/holiday_tagger.py --input /path/to/your/authorized/hotel_bookings.csv --offline
```

## Privacy and Project Status

- The original CSV is **not** published because it contains customer names and customer attributes.
- The PBIX is **not** published because the embedded model contains customer-level fields, and its cancellation-rate visuals need reconciliation.
- Only aggregate result CSVs and visual summaries are shared.
- The assignment fallback holiday list is limited and may not include every state-specific, local, or lunar-calendar observance.
- The source data covers 2024 only.
- The project remains **in progress**; visuals and aggregate outputs are included, while PBIX publication and additional validation remain outstanding.

## Author

**Rohit Jaiswal** · Data Analyst Portfolio

[GitHub Profile](https://github.com/itsrohit86) · [LinkedIn](https://www.linkedin.com/in/rohit-j-34a394224/)
