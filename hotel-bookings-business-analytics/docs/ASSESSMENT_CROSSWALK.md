# Assessment-to-Repository Crosswalk

| Assessment item | Published evidence |
|---|---|
| Section 1 B1-B3: data quality | `sql/01_initial_data_exploration.sql` and `results/data_quality_summary.csv` |
| Section 2 B1: discount intensity by channel | `sql/05_section2_discount_case.sql`, `results/channel_discount_intensity.csv`, and `assets/analytical-findings.svg` |
| Section 2 B2: OTA customer mix | `sql/05_section2_discount_case.sql`, `results/ota_customer_segment_mix.csv`, `results/ota_customer_loyalty_mix.csv`, and `results/ota_customer_city_mix.csv` |
| Section 2 B3: OTA coupon behaviour | `sql/05_section2_discount_case.sql`, `results/ota_coupon_comparison.csv`, and `assets/analytical-findings.svg` |
| Section 2 B4: pullback scenario and leading indicator | `docs/RECOMMENDATIONS.md` and the weekly OTA Individual booking query in `sql/05_section2_discount_case.sql` |
| Section 3: normalized schema and index | `sql/02_create_normalized_schema.sql` |
| Section 3: data load and cleaning | `sql/03_load_and_clean_tables.sql` |
| Section 3 B-Q1 and B-Q2 | `sql/04_business_questions.sql`, `results/top_room_type_by_property_type.csv`, and `results/monthly_realized_revenue_2024.csv` |
| Section 4: holiday API mini-project | `python/holiday_tagger.py`, `python/README.md`, and `results/holiday_proximity_summary.csv` |
| Quantified insight | `docs/KEY_FINDINGS.md` and `assets/analytical-findings.svg` |
| AI use and manual verification | `docs/AI_USAGE_AND_VERIFICATION.md` |

The supplied Answer.pdf covers Sections 1-3. The holiday tagger script, README, insight note, and fallback dates cover the Section 4 mini-project separately. Raw input data and the PBIX are not published because the submitted files contain customer-level fields.
