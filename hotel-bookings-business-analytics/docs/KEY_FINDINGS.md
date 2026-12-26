# Key Findings

All findings below were recalculated from the supplied 12,000-row CSV using the assessment validity rules: checkout after check-in, booking date on/after customer signup, and positive room count. The valid analysis set contains **11,661 bookings**. Currency is INR.

## Section 1 — Data quality

- 12,000 source bookings, 800 customer IDs, 60 property IDs, and no duplicate booking IDs.
- Four property-name values appear in multiple cities: Hilltop Inn (Chennai, Udaipur), Royal Orchid (Chennai, Goa), Sea Breeze Resort (Chennai, Goa), and The Grand Plaza (Bangalore, Kochi). Use property_id for entity joins.
- The two no-coupon encodings are a blank string and literal NONE. There are 4,128 real-coupon bookings (34.40%); 7,872 (65.60%) have no coupon.
- 50 cancelled bookings contain a review rating. Exclude these from the reviews table.
- 120 invalid stays, 163 bookings before customer signup, and 60 zero-room rows were found. Violations overlap; 339 unique rows are excluded, leaving 11,661 valid rows.
- Customer and property attributes are internally consistent by their respective IDs.
- Corporate reviews use a 1-10 scale; Individual and Group use 1-5. Do not compare raw averages across segments without normalization.
- All 120 stay-night mismatches and 20 amount-formula mismatches occur in rows removed by the validity rules.

## Section 2 — Discount erosion

- Platform-wide discount intensity: **5.34%**.
- OTA discount intensity: **7.31%**, which is **1.97 percentage points** above the platform average.
- Completed OTA coupon bookings have approximately **19.97%** discount depth. By code: APPDEAL 20.04%, FEST15 20.96%, SAVE10 19.31%, WELCOME 19.42%.
- OTA over-indexes on Individual customers (+8.03 pp) and under-indexes on Corporate customers (-10.06 pp). City and loyalty-tier shares are much closer to platform mix.
- Using one cancellation definition (Cancelled / all valid bookings, including No-Show), OTA cancellation rates are **22.06% without coupons** and **21.89% with coupons**.
- For Completed OTA bookings, average booking-level net amount per room is **₹23,126 without coupons** and **₹20,096 with coupons**. The coupon group is ₹3,030 (13.1%) lower. This is an association, not proof that coupons caused the difference.

## Section 3 — SQL challenge

- Corrected B-Q1 ranks by completed booking count, as requested. Standard is the top room type for all property types: Budget 1,437; Luxury 520; Mid-Range 1,745; Premium 795. The submitted query ranked by revenue and incorrectly selected Deluxe.
- B-Q2 full-year cumulative realized revenue is **₹288,217,392.61 (₹28.82 crore)** across 9,076 Completed bookings in the filtered dataset.

## Section 4 — Holiday-proximity tagger

Using the assignment fallback date list, **2,653 / 11,661 valid bookings (22.75%)** have check-ins within ±2 calendar days of a listed holiday.

| Measure | Holiday proximity | Ordinary |
|---|---:|---:|
| All valid bookings | 2,653 | 9,008 |
| Completed bookings | 2,055 | 7,021 |
| Cancellation rate (all valid bookings) | 19.79% | 18.97% |
| Average booking value (Completed) | ₹30,418.97 | ₹32,147.33 |
| Average ADR (Completed) | ₹7,639.25 | ₹8,182.52 |
| Average stay nights (Completed) | 2.85 | 2.86 |

Holiday-proximity booking value is 5.38% lower, average ADR is 6.64% lower, and cancellation rate is 0.82 pp higher. Average stay length is virtually unchanged. These are descriptive associations, not causal effects.
