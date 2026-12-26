# Power BI Report Overview

The submitted Power BI file (Section-02.pbix) contains a multi-page report for the Discount Erosion case study. This document records the described Power Query, DAX, and visual workflow. The PBIX itself is not published while its embedded model contains customer-level fields such as customer_name and customer_home_city.

## 1. Power Query ETL

### Source ingestion and explicit data types
- Imported the `hotel_bookings.csv` source.
- Cast date fields to Date.
- Cast pricing fields to Decimal Number.
- Cast room and night counts to Whole Number.

### Row validity flag
Created a Boolean Custom Column `Is_Valid`:

```powerquery
[checkout_date] > [checkin_date]
and [booking_date] >= [customer_signup_date]
and [num_rooms] > 0
```

Filtered to TRUE (11,661 rows) and removed the helper column after filtering.

### Coupon normalization
Created `Coupon_Status` after trimming whitespace and normalizing text case:
- null, blank, whitespace, or `NONE` → No Coupon
- other non-empty code → With Coupon

This provides a consistent coupon dimension for the OTA comparisons.

## 2. DAX semantic measures

The model uses the following measure patterns, as described in the project notes:

- **Completed Gross Revenue:** `CALCULATE()` with `SUMX()` over Completed bookings, summing gross booking value (`total_amount + discount_amount`).
- **Completed Discount:** Completed-only sum of `discount_amount`.
- **Net Revenue:** Completed-only sum of `total_amount`.
- **Discount Intensity %:** `DIVIDE([Completed Discount], [Completed Gross Revenue])`, with a safe zero-denominator result.
- **OTA Share % / Platform Share %:** use `CALCULATE()`, `COUNTROWS()`, and `ALLSELECTED()` to compare channel mix with the currently selected platform population by customer segment, loyalty tier, and home city.
- **Cancellation Rate %:** cancelled booking count divided by all clean bookings within the current filter context, including No-Show in the denominator population for the published comparison.
- **Avg Net Amt per Room (Completed):** use `CALCULATE()` and `AVERAGEX()` over Completed bookings, averaging `total_amount / num_rooms` for positive room counts.

Exact model formula text is not reproduced here because the public PBIX is withheld; this summary describes the formula design and filter intent.

## 3. Report visuals and layout

1. **B1 — Discount landscape:** sorted clustered column chart by booking channel, highlighting the OTA discount-intensity outlier (7.31%). A summary table includes completed bookings, completed gross revenue, discount, net revenue, and discount intensity.
2. **B2 — Customer mix:** share tables compare OTA share with platform share for customer segment, loyalty tier, and customer home city. Segment is the main mix differentiator: OTA over-indexes Individual customers by 8.03 pp and under-indexes Corporate customers by 10.06 pp.
3. **B3 — Coupon behaviour:** page-level filter `booking_channel = "OTA"`; summary table and paired clustered column charts compare cancellation rate and average net amount per room by Coupon_Status.

## 4. Published aggregate comparison

| Metric | No Coupon | With Coupon |
|---|---:|---:|
| Valid OTA bookings | 2,734 | 1,398 |
| Completed bookings | 2,048 | 1,054 |
| Cancellation rate | 22.06% | 21.89% |
| Average net amount per room (Completed) | ₹23,126 | ₹20,096 |

The published comparison uses a consistent cancellation-rate definition: Cancelled divided by all valid OTA bookings, including No-Show. The difference is small (0.17 pp); coupon bookings show a 13.1% lower average net amount per room. This is descriptive, not causal.

## 5. Validation issue to resolve before publishing the PBIX

The screenshots in the submitted assessment show multiple B3 cancellation-rate outputs: the chart, table, and narrative were based on different populations. The public aggregate results and SQL now standardize the measure as Cancelled / all valid bookings, including No-Show. Before publishing the PBIX, the author should verify that the DAX measure and every B3 visual use that same denominator and filter context.

## 6. Privacy and publication

The PBIX model contains customer-level columns including `customer_name` and `customer_home_city`. The file is held back until the embedded model is anonymized or replaced with an aggregate-only demonstration dataset. The public GitHub project includes report documentation and aggregate-only chart assets instead of customer-level data.
