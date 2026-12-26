# Holiday-Proximity Demand Tagger

## What it does
Calls the Nager.Date public-holiday API for India in 2024 (with an assignment fallback if the API fails), tags valid check-ins within ±2 calendar days of a listed date, and compares holiday-proximity bookings with ordinary bookings.

## Run it
1. Install: pip install -r python/requirements.txt
2. Place your authorized source CSV at data/hotel_bookings.csv, or pass a path with --input.
3. Run: python python/holiday_tagger.py
4. Offline reproduction: python python/holiday_tagger.py --offline

## Design decisions
- Dates are explicitly parsed as DD-MM-YYYY.
- Cancellation rate uses all valid bookings (Completed, Cancelled, No-Show); booking value, ADR, and stay averages use Completed bookings only.
- The script exports aggregate results only, not row-level customer records.

## Limitation
The ±2-day check-in rule is a proximity proxy, not a full definition of a long weekend. Public-holiday data does not cover every state-specific or lunar-calendar observance. The fallback is a bounded list supplied for this assessment, not a complete Indian holiday calendar.
