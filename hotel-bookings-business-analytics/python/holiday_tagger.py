"""
Holiday-Proximity Demand Tagger (India, 2024)

Tags valid 2024 hotel bookings with check-ins within +/- 2 calendar days of
a date returned by Nager.Date. Uses a bounded fallback list if the API fails.
Writes aggregate results only; it does not export row-level customer data.
"""
from __future__ import annotations
import argparse
from pathlib import Path
import pandas as pd
import requests

API_URL = "https://date.nager.at/api/v3/PublicHolidays/2024/IN"
PROJECT_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_INPUT = PROJECT_ROOT / "data" / "hotel_bookings.csv"
DEFAULT_OUTPUT = PROJECT_ROOT / "results" / "holiday_proximity_summary.csv"

# Fallback dates supplied for this assessment; not a complete list of every
# state-specific, local, optional, or lunar-calendar observance.
FALLBACK_HOLIDAYS_2024_IN = [
    "2024-01-26", "2024-03-25", "2024-03-29", "2024-04-11",
    "2024-04-17", "2024-04-21", "2024-05-23", "2024-06-17",
    "2024-07-17", "2024-08-15", "2024-08-26", "2024-09-16",
    "2024-10-02", "2024-10-12", "2024-10-31", "2024-11-15",
    "2024-12-25",
]

REQUIRED_COLUMNS = {
    "booking_id", "customer_signup_date", "booking_date", "checkin_date",
    "checkout_date", "num_rooms", "nights", "adr", "total_amount",
    "booking_status",
}


def fallback_holidays():
    return pd.to_datetime(FALLBACK_HOLIDAYS_2024_IN, format="%Y-%m-%d")


def fetch_holidays(url=API_URL, timeout=10):
    """Fetch API dates or use the assignment fallback after a handled failure."""
    try:
        response = requests.get(url, timeout=timeout)
        response.raise_for_status()
        payload = response.json()
        if not isinstance(payload, list) or not payload:
            raise ValueError("API response was empty or not a list.")
        dates = pd.to_datetime(
            [item["date"] for item in payload],
            format="%Y-%m-%d",
            errors="raise",
        )
        return pd.DatetimeIndex(dates).normalize().unique(), "Nager.Date API"
    except (requests.RequestException, ValueError, KeyError, TypeError) as exc:
        print(f"Holiday API unavailable ({exc}); using fallback dates.")
        return fallback_holidays(), "Assignment fallback list"


def load_valid_bookings(csv_path: Path):
    if not csv_path.exists():
        raise FileNotFoundError(
            f"CSV not found: {csv_path}. Place your authorized source at "
            "data/hotel_bookings.csv or pass --input."
        )

    frame = pd.read_csv(csv_path, keep_default_na=False)
    missing = REQUIRED_COLUMNS.difference(frame.columns)
    if missing:
        raise ValueError(f"Missing required columns: {sorted(missing)}")

    # Source dates are DD-MM-YYYY. Parse explicitly to avoid month/day ambiguity.
    for col in [
        "customer_signup_date", "booking_date", "checkin_date", "checkout_date"
    ]:
        frame[col] = pd.to_datetime(
            frame[col].astype("string").str.strip(),
            format="%d-%m-%Y",
            errors="coerce",
        )
    for col in ["num_rooms", "nights", "adr", "total_amount"]:
        frame[col] = pd.to_numeric(frame[col], errors="coerce")

    numeric_cols = ["num_rooms", "nights", "adr", "total_amount"]
    invalid_required = (
        frame[["customer_signup_date", "booking_date", "checkin_date", "checkout_date"]]
        .isna().any(axis=1)
        | frame[numeric_cols].isna().any(axis=1)
    )
    invalid_stay = frame["checkout_date"].le(frame["checkin_date"])
    booking_before_signup = frame["booking_date"].lt(frame["customer_signup_date"])
    nonpositive_rooms = frame["num_rooms"].le(0)
    outside_2024 = frame["checkin_date"].dt.year.ne(2024)

    valid_mask = ~(
        invalid_required
        | invalid_stay
        | booking_before_signup
        | nonpositive_rooms
        | outside_2024
    )
    clean = frame.loc[valid_mask].copy()
    audit = {
        "source_rows": int(len(frame)),
        "invalid_required_fields": int(invalid_required.sum()),
        "invalid_stay_dates": int(invalid_stay.sum()),
        "booking_before_signup": int(booking_before_signup.sum()),
        "nonpositive_room_counts": int(nonpositive_rooms.sum()),
        "checkin_outside_2024": int(outside_2024.sum()),
        "valid_2024_rows": int(len(clean)),
        "excluded_unique_rows": int((~valid_mask).sum()),
    }
    return clean, audit


def tag_bookings(bookings, holiday_dates, window_days=2):
    dates_in_window = set()
    for holiday in holiday_dates:
        day = pd.Timestamp(holiday).date()
        for offset in range(-window_days, window_days + 1):
            dates_in_window.add((pd.Timestamp(day) + pd.Timedelta(days=offset)).date())

    tagged = bookings.copy()
    tagged["holiday_tag"] = tagged["checkin_date"].dt.date.map(
        lambda day: "Holiday (±2d)" if day in dates_in_window else "Ordinary"
    )
    tagged["is_cancelled"] = tagged["booking_status"].eq("Cancelled").astype(int)
    return tagged


def summarize(tagged):
    """Cancellation rate uses all valid rows incl. No-Show; averages use Completed."""
    rows = []
    for label, group in tagged.groupby("holiday_tag", sort=True):
        completed = group.loc[group["booking_status"].eq("Completed")]
        rows.append({
            "holiday_tag": label,
            "all_valid_bookings": int(group["booking_id"].count()),
            "completed_bookings": int(len(completed)),
            "cancelled_bookings": int(group["booking_status"].eq("Cancelled").sum()),
            "no_show_bookings": int(group["booking_status"].eq("No-Show").sum()),
            "cancellation_rate_all_valid_pct": round(group["is_cancelled"].mean() * 100, 2),
            "avg_booking_value_completed_inr": round(completed["total_amount"].mean(), 2),
            "avg_adr_completed_inr": round(completed["adr"].mean(), 2),
            "avg_stay_nights_completed": round(completed["nights"].mean(), 2),
        })
    return pd.DataFrame(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, default=DEFAULT_INPUT)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--offline", action="store_true",
                        help="Skip the API and use the assessment fallback dates.")
    args = parser.parse_args()

    clean, audit = load_valid_bookings(args.input)
    if args.offline:
        holidays, source = fallback_holidays(), "Assignment fallback list (offline)"
    else:
        holidays, source = fetch_holidays()

    tagged = tag_bookings(clean, holidays, window_days=2)
    summary = summarize(tagged)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    summary.to_csv(args.output, index=False)

    print("\n=== Data-quality audit ===")
    for key, value in audit.items():
        print(f"{key}: {value}")
    print(f"Holiday source: {source}")
    print("\n=== Holiday-proximity comparison ===")
    print(summary.to_string(index=False))
    print(f"\nSaved aggregate results to: {args.output}")
    print("No row-level customer records were exported.")


if __name__ == "__main__":
    main()
