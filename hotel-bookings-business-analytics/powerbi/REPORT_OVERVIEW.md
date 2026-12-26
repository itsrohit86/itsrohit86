# Power BI Report Overview

The submitted Power BI file (Section-02.pbix) has five report pages. The report definition shows the structure below. The PBIX itself is not published here while its embedded model contains customer-level fields such as customer_name and customer_home_city.

## Report sections

### B1 — Discount landscape (two pages)
- Clustered column chart: Discount Intensity by Booking Channel (Completed Bookings).
- Summary table: Completed Bookings, Completed Gross Revenue, Total Discount, Net Revenue, and Discount Intensity %.

### B2 — OTA customer mix
Three share tables compare OTA mix with platform mix by customer segment, customer home city, and loyalty tier.

### B3 — OTA coupon behaviour (two pages)
- Table: booking group, booking counts, completed/cancelled counts, cancellation rate, and average net amount per room for completed bookings.
- Two clustered-column visuals: cancellation rate and completed-booking average net amount per room.

## Quality issue found in submitted B3 page

The B3 chart, table, and written finding use different cancellation-rate populations:
- Chart: raw OTA records including No-Show.
- Table: Completed + Cancelled records, excluding No-Show from the denominator.
- Written finding: cleaned records including No-Show.

This public analysis uses one consistent definition: Cancelled / all valid OTA bookings, including No-Show. See docs/QUALITY_REVIEW_AND_FIXES.md.

Before publishing the PBIX:
1. Remove or anonymize customer-identifying values from the embedded model.
2. Reconcile B3 cancellation-rate measures across visuals, table, and narrative.
3. Re-export and verify all report pages.

The charts in assets/ are PNG renders generated from recalculated aggregate results, not screenshots of the unreconciled PBIX.
