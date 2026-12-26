# Quality Review: Problems Found and Fixes

## 1. B-Q1 ranked the wrong metric

The task asks for the room type with the **most Completed bookings** per property type. The submitted query used DENSE_RANK ordered by SUM(total_amount), ranking revenue instead of booking count. The screenshot therefore showed Deluxe as the winner.

The corrected query orders by COUNT(booking_id) DESC. On cleaned data, Standard wins in every property type: Budget 1,437; Luxury 520; Mid-Range 1,745; Premium 795.

DENSE_RANK preserves ties at rank 1. ROW_NUMBER forces one row to win; RANK leaves rank gaps after ties.

## 2. B3 cancellation-rate figures used different populations

The submitted B3 outputs do not reconcile:
- Chart: raw OTA rows, including No-Show (22.28% no coupon; 21.67% with coupon).
- Table: Completed + Cancelled only, excluding No-Show (23.00%; 22.29%).
- Written finding: cleaned data with No-Show included (22.06%; 21.89%).

This project standardizes the primary rate as **Cancelled / all valid OTA bookings**, including No-Show. Corrected figures are 22.06% without coupon and 21.89% with coupon.

Average net amount per room is the mean of total_amount / num_rooms per Completed booking. On the same cleaned population it is approximately ₹23,126 without coupons and ₹20,096 with coupons.

## 3. B1 omitted the platform benchmark

The written finding reported OTA's 7.31% but omitted the required platform-wide intensity and gap. The recalculated platform intensity is 5.34%, so OTA is 1.97 pp above the platform benchmark.

## 4. B4 calls a scenario estimate "margin recovery"

Halving OTA coupon discount depth from about 20% to 10% implies approximately ₹38.28 lakh in gross discount-spend savings at flat volume. Applying the 15% coupon-booking attrition assumption gives ₹32.54 lakh of modeled discount-spend savings.

This is **not proven net margin recovery**. The source does not include commission, cost of service, contribution margin, or revenue lost from customers who stop booking. Present the number as an assumption-based scenario, not achieved profit.

## 5. Holiday tagger portability and privacy

The submitted Python script had a machine-specific Windows CSV path, implicit date parsing, and exported a row-level CSV containing customer attributes.

The revised script accepts input/output paths, parses dates explicitly as DD-MM-YYYY, supports offline fallback, calculates ADR, reports cleaning counts, and writes only an aggregate summary.

## 6. PBIX publication is held pending privacy and measure review

The PBIX model contains customer-level fields including customer_name and customer_home_city. It is not included in the public repository until the embedded data is anonymized. The B3 cancellation measure must also be consistent across chart, table, and text.
