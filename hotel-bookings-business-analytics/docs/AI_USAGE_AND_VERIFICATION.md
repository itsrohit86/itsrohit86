# AI Usage & Verification Note

The project author disclosed AI assistance for scaffolding a Python Requests API call, a try/except error-handling block, and pandas aggregation logic in the mini-project.

The author reported these manual checks and corrections:
1. Added keep_default_na=False so the literal string None in customer_loyalty_tier is not silently converted to NaN.
2. Applied the invalid-stay, booking-before-signup, and zero-room filters before analysis.
3. Restricted booking value and stay length to Completed bookings while retaining all valid booking statuses for cancellation-rate calculation.
4. Added an offline fallback list so the mini-project can still run if the public holiday API errors or returns no data.

Portfolio review also corrected explicit DD-MM-YYYY parsing, aggregate-only output, and the Section 3 B-Q1 ranking metric. The revised script is published separately and can be explained and reproduced.
