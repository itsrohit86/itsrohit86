# Project Walkthrough — What I Did and How I Did It

This document explains the complete workflow from the original assessment dataset to the business findings. It is written as a reproducible project walkthrough, not simply a list of tools.

> **Dataset:** 12,000 hotel-booking records and 28 columns  
> **Analysis grain:** one row per booking in the source table  
> **Final quality-filtered population:** 11,661 valid bookings, including 9,076 Completed bookings  
> **Tools:** Power Query M, Power BI DAX, MySQL 8.0+, Python, pandas, Requests, Nager.Date API

---

## Project workflow at a glance

1. Profile the raw data and understand its grain.
2. Identify key, date, domain, NULL, and encoding problems.
3. Clean the data and create a consistent validity flag in Power Query.
4. Build Power BI measures for realized revenue, discount intensity, channel mix, cancellations, and per-room value.
5. Design labelled visuals to answer the discount-erosion case study.
6. Normalize the source into customer, property, booking, and review tables in MySQL.
7. Load the parent tables first, then child tables, applying data-integrity rules.
8. Answer business questions with CTEs and window functions.
9. Enrich check-in dates with the Indian public-holiday calendar through a Python API integration.
10. Compare holiday-proximity and ordinary bookings, document limitations, and publish aggregate-only outputs.

---

# Section 1 — Data Quality & Profiling

## 1.1 Understand the source schema and grain

I started by profiling the complete source file before building measures or analytical queries.

- 12,000 raw booking records.
- 28 columns.
- One row represents one booking.
- `booking_id` identifies the booking.
- `customer_id` and `property_id` identify the customer and property entities.
- Customer and property attributes are repeated across booking rows because the source is denormalized.

The columns cover booking identifiers, customer attributes, property attributes, booking dates, room details, booking channel, pricing, payment, booking status, and review details.

## 1.2 Entity resolution: use IDs, not names

A property name is not a reliable unique key. Four property-name values appear across more than one city:

- Hilltop Inn — Chennai and Udaipur
- Royal Orchid — Chennai and Goa
- Sea Breeze Resort — Chennai and Goa
- The Grand Plaza — Bangalore and Kochi

I therefore treated `property_id` as the property identifier for joins and aggregations. Grouping only by `property_name` could incorrectly combine distinct properties.

## 1.3 Find inconsistent NULL and category encodings

The source uses two representations for a booking without a coupon:

- Blank text: `''`
- Literal text: `'NONE'`

Both must be interpreted as **No Coupon**.

A separate parsing trap exists in `customer_loyalty_tier`: the literal string `'None'` is a valid category meaning no loyalty tier. It must be preserved as a string instead of silently becoming a missing value.

In Python, this is why the workflow uses:

```python
pd.read_csv(csv_path, keep_default_na=False)
```

In SQL, the coupon field is standardized with `TRIM()`, `UPPER()`, `NULLIF()`, and `CASE` logic.

## 1.4 Apply business-rule validation

I applied the assessment's three row-level validity rules:

| Rule | Invalid condition |
|---|---|
| Stay-date integrity | `checkout_date <= checkin_date` |
| Signup-date integrity | `booking_date < customer_signup_date` |
| Positive room quantity | `num_rooms <= 0` |

The individual counts overlap, so they must not be added together to calculate the total exclusions.

- 120 rows had invalid stay dates.
- 163 rows had a booking date before customer signup.
- 60 rows had zero or negative rooms.
- 339 **unique** rows failed at least one of the rules.
- 11,661 rows remained after applying the combined filter.
- 9,076 of the retained rows had `booking_status = 'Completed'`.

## 1.5 Flag review and revenue integrity issues

- 50 Cancelled bookings contained review ratings, which is an impossible business combination for this assessment. These rows were flagged and excluded from the review table load.
- Review scales differ: Corporate ratings use 1–10 while Individual and Group ratings use 1–5. Raw cross-segment averages are not comparable without normalization.
- Only Completed bookings count as realized revenue. Cancelled and No-Show records contain would-have-been booking amounts and must not be included in realized-revenue totals.

**Output of Section 1:** a documented set of data-quality rules and an analysis population of 11,661 valid bookings.

---

# Section 2 — Discount Erosion Case Study (Power BI)

The business problem was to find where discount spending is concentrated, understand whether the heaviest-discount channel behaves differently, and check whether coupons improve booking behaviour enough to justify their cost.

## 2.1 Ingest and type the source in Power Query

I imported `hotel_bookings.csv` into Power BI using Power Query.

I applied explicit data types before building measures:

- Date fields → Date
- Pricing fields such as `adr`, `discount_amount`, and `total_amount` → Decimal Number
- Counts such as `num_rooms` and `nights` → Whole Number

Explicit types reduce the risk of text/number comparisons, incorrect date logic, and implicit conversions in later measures.

## 2.2 Create a row-validity flag in M

I created a Boolean Custom Column named `Is_Valid` using the assessment rules:

```powerquery
[checkout_date] > [checkin_date]
and [booking_date] >= [customer_signup_date]
and [num_rooms] > 0
```

I filtered the table to `Is_Valid = TRUE`, which retained 11,661 rows, and then removed the helper column from the analytical model.

## 2.3 Standardize coupon status in M

I created `Coupon_Status` to classify the blank and `NONE` encodings consistently.

The logic trims whitespace and compares the upper-cased text:

- Null, blank, whitespace, or `NONE` → **No Coupon**
- Any other coupon code → **With Coupon**

This creates one consistent dimension for coupon-versus-no-coupon measures and visuals.

## 2.4 Build DAX measures for realized financials

The financial measures use the assessment's realized-revenue definition: only Completed bookings contribute.

- **Completed Gross Revenue:** use `CALCULATE()` with `SUMX()` to iterate through Completed booking rows and sum `total_amount + discount_amount`.
- **Completed Discount:** sum `discount_amount` for Completed bookings.
- **Net Revenue:** sum `total_amount` for Completed bookings.
- **Discount Intensity %:** divide Completed Discount by Completed Gross Revenue with `DIVIDE()` to guard against a zero denominator.

The calculation is:

```text
Discount Intensity % =
    Completed Discount / Completed Gross Revenue
```

where gross revenue is `total_amount + discount_amount`.

## 2.5 Compare OTA mix with the platform

For customer segment, loyalty tier, and customer home city, I compared the share of OTA bookings with the corresponding share across the full selected platform population.

The model uses DAX context functions such as:

- `CALCULATE()` to apply the OTA channel filter.
- `COUNTROWS()` to count bookings.
- `ALLSELECTED()` to retain the selected report context while comparing OTA with the platform total.

The segment mix is the main differentiator:

- Individual customers are over-represented in OTA by **8.03 percentage points**.
- Corporate customers are under-represented by **10.06 percentage points**.
- City and loyalty-tier distributions are much closer to the platform mix.

## 2.6 Compare coupons inside the OTA channel

I created:

- **Cancellation Rate %:** cancelled bookings divided by all valid bookings in the current filter context. The standardized project comparison includes No-Show bookings in the denominator population.
- **Avg Net Amt per Room (Completed):** use `CALCULATE()` and `AVERAGEX()` over Completed bookings, calculating `total_amount / num_rooms` for each booking with a positive room count.

The OTA-only results are:

| Metric | No Coupon | With Coupon |
|---|---:|---:|
| Valid OTA bookings | 2,734 | 1,398 |
| Completed bookings | 2,048 | 1,054 |
| Cancellation rate | 22.06% | 21.89% |
| Average net amount per room (Completed) | ₹23,126 | ₹20,096 |

The cancellation-rate gap is only 0.17 percentage points. The coupon group has a 13.1% lower average net amount per room. This comparison is descriptive; it does not prove that coupons caused the lower value.

## 2.7 Build and format report visuals

The report layout uses labelled visual elements to answer each question:

1. **Discount landscape:** a sorted clustered column chart comparing discount intensity by booking channel, with the OTA outlier highlighted.
2. **Booking-channel summary:** a table with completed bookings, gross revenue, total discount, net revenue, and discount intensity.
3. **Customer-mix comparison:** tables for customer segment, loyalty tier, and home city, comparing OTA share with platform share.
4. **OTA coupon summary:** apply a page-level filter of `booking_channel = "OTA"` and compare coupon status.
5. **Coupon behaviour charts:** side-by-side clustered column charts for cancellation rate and average net amount per room.

The Power BI report is documented in [REPORT_OVERVIEW.md](../powerbi/REPORT_OVERVIEW.md). The PBIX is not part of the public repository while its embedded customer-level data remains to be anonymized and its original B3 visuals are being reconciled.

---

# Section 3 — Relational Modeling & Analytical Queries (MySQL)

## 3.1 Stage the flat source

I loaded the denormalized CSV into a source/staging table named `hotel_bookings` for profiling and transformation.

## 3.2 Design the normalized relational schema

I decomposed the repeated customer and property attributes into separate parent tables, with bookings referencing those entities. Review data is separated because it is optional/sparse.

| Table | Role | Key |
|---|---|---|
| `customers` | Customer attributes | `customer_id` primary key |
| `properties` | Property attributes | `property_id` primary key |
| `bookings` | Booking transaction | `booking_id` primary key; foreign keys to customer and property |
| `reviews` | Optional review data | `booking_id` primary key and foreign key to bookings |

The schema uses:

- `DECIMAL(10,2)` for monetary fields.
- `PRIMARY KEY` and `FOREIGN KEY` constraints to maintain entity relationships.
- `UNIQUE(property_name, property_city)` to prevent duplicate property-name/city combinations.
- `CHECK(checkout_date > checkin_date)` to prevent invalid stay dates.
- `CHECK(num_rooms > 0)` to prevent nonpositive room counts.
- Composite index `idx_bookings_status_checkin` on `bookings(booking_status, checkin_date)` to support status-filtered date-range queries.

The DDL is in [02_create_normalized_schema.sql](../sql/02_create_normalized_schema.sql).

## 3.3 Load parent tables before child tables

The DML follows the foreign-key dependency order:

1. Load unique customers using `INSERT INTO ... SELECT DISTINCT`.
2. Normalize blank loyalty tiers while retaining the literal `None` category using `COALESCE(NULLIF(TRIM(...), ''), 'None')`.
3. Load unique properties.
4. Load bookings after applying the three validity filters, and standardize coupon placeholders with a `CASE` expression.
5. Load reviews using an `INNER JOIN` to the successfully loaded bookings, excluding Cancelled bookings and empty review ratings.

This parent-first order ensures that referenced customer and property records exist before booking rows are inserted.

## 3.4 B-Q1 — rank the room type by Completed booking count

**Important correction:** the assessment asks for the room type with the most Completed bookings per property type. An early query draft used `SUM(total_amount) DESC`, which ranks by revenue and answers a different question.

The published query was corrected to:

```sql
DENSE_RANK() OVER (
    PARTITION BY property_type
    ORDER BY COUNT(booking_id) DESC
)
```

This preserves ties at rank 1. The final cleaned results show Standard as the top room type for Budget, Luxury, Mid-Range, and Premium properties.

## 3.5 B-Q2 — monthly realized revenue and running total

I used:

- A CTE to aggregate Completed booking revenue by check-in month.
- `DATE_FORMAT(checkin_date, '%Y-%m')` to create a month key.
- `SUM(monthly_revenue) OVER (ORDER BY revenue_month)` to calculate a cumulative running total.

The final 2024 cumulative realized revenue is **₹288,217,392.61 (approximately ₹28.82 crore)** across 9,076 Completed bookings.

The query is in [04_business_questions.sql](../sql/04_business_questions.sql), and monthly output is in [monthly_realized_revenue_2024.csv](../results/monthly_realized_revenue_2024.csv).

---

# Section 4 — Holiday-Proximity Demand Tagger (Python, Requests & pandas)

The mini-project enriches the booking dataset with public-holiday dates from an external API, then compares the booking behaviour around those dates with ordinary dates.

## 4.1 Call the Nager.Date public-holiday API

The script requests the 2024 India public-holiday list:

```python
requests.get(API_URL, timeout=10)
```

It checks the HTTP response with `raise_for_status()`, parses the returned date values, and handles request, response, and data-format errors in a `try/except` block.

If the API fails or returns an empty/invalid response, the script uses the assessment's 17-date fallback list so the mini-project can still run offline.

## 4.2 Load and clean with pandas

The script reads the CSV with:

```python
pd.read_csv(csv_path, keep_default_na=False)
```

This preserves the literal loyalty-tier value `None`.

It converts numeric fields using `pd.to_numeric(..., errors="coerce")` and parses the date fields. The public version makes the source date format explicit as DD-MM-YYYY to avoid ambiguous day/month interpretation.

It then applies the same stay-date, signup-date, and positive-room rules as the SQL and Power BI workflow, and limits the holiday analysis to 2024 check-ins.

## 4.3 Engineer the holiday-proximity feature

For each valid check-in, the script checks whether its date is within two calendar days before or after any listed public holiday:

```python
abs((checkin_date - holiday_date).days) <= 2
```

The resulting category is:

- `Holiday (±2d)`
- `Ordinary`

This is a date-proximity feature for the assessment; it is a proxy and does not establish that a booking was caused by a holiday or formed part of a long weekend.

## 4.4 Aggregate each measure using the correct population

- Cancellation rate is calculated on **all valid bookings**, including Completed, Cancelled, and No-Show.
- Average booking value, ADR, and stay length are calculated on **Completed bookings only**, because those are the realized stays.

The submitted workflow used separate `groupby().agg()` summaries and joined the results. The public repository version keeps the same measure-population distinction but exports only aggregate results to avoid exposing customer-level records.

## 4.5 Holiday-proximity result

| Measure | Holiday proximity | Ordinary |
|---|---:|---:|
| Valid bookings | 2,653 | 9,008 |
| Cancellation rate | 19.79% | 18.97% |
| Average completed booking value | ₹30,418.97 | ₹32,147.33 |
| Average completed ADR | ₹7,639.25 | ₹8,182.52 |
| Average completed stay | 2.85 nights | 2.86 nights |

Holiday-proximity bookings have a 5.38% lower average completed booking value and a 6.64% lower average ADR, while cancellation rate is 0.82 percentage points higher. Average stay length is almost unchanged.

These are descriptive results for this 2024 dataset and the fallback date list. They should not be interpreted as causal or generalized to other years without new data and validation.

---

## AI Assistance and Manual Verification

AI was used to scaffold selected Python components: the Requests API call, a try/except error-handling block, and pandas aggregation logic. The author then reviewed and corrected the implementation, including preserving the literal `None` tier, applying the specified filters, separating all-booking cancellation from Completed-only financial metrics, and adding a fallback holiday list.

See [AI Usage & Verification](./AI_USAGE_AND_VERIFICATION.md).

## Reproducibility, privacy, and limitations

- Raw booking data is not included in this public repository because it contains customer-level attributes.
- The PBIX is withheld until embedded customer information is anonymized and all B3 measures are consistent.
- The public Python script exports aggregate-only outputs rather than the original row-level tagged file.
- The fallback holiday list is limited to the dates supplied with the assessment; it may omit state, local, optional, or lunar-calendar observances.
- The project is based on 2024 data and does not prove causal effects of discounts or public holidays.
