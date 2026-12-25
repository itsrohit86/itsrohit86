# AI Usage & Verification Note

The project author disclosed the following AI assistance in the supplied note:

- An AI assistant was used to scaffold the Python Requests API call.
- An AI assistant was used to scaffold a try/except error-handling block.
- An AI assistant was used to scaffold pandas aggregation logic for Section 4.

## Checks and fixes reported by the author

1. Added `keep_default_na=False` to `pd.read_csv()` so the text value `None` in `customer_loyalty_tier` is not silently converted to NaN (Footnote 7).
2. Applied the Footnote 1, 2, and 3 cleaning filters before tagging; restricted booking value and stay length to Completed bookings only (Footnote 8), while retaining all clean bookings for cancellation-rate calculation.
3. Added a fallback list of the 17 official 2024 Indian Gazetted Holidays so the script can fail gracefully if the Nager.Date API returns an error or an empty response for India.

The associated Section 4 Python script was not part of this upload batch. This note records the disclosed use and verification; it does not substitute for reviewing that script.
