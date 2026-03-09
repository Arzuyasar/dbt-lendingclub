# dbt-lendingclub

A [dbt](https://www.getdbt.com/) project that transforms raw
[Lending Club](https://www.lendingclub.com/) loan data into clean,
analytics-ready tables for portfolio performance reporting.

## Project structure

```
models/
├── staging/                          # Light transformations on raw source data
│   ├── sources.yml                   # Source definitions with column descriptions
│   ├── stg_lendingclub__loans.sql    # Rename and type-cast raw loan columns
│   └── stg_lendingclub__loans.yml    # Column-level tests and documentation
├── intermediate/                     # Derived metrics reused across marts
│   └── int_loans_with_payment_metrics.sql  # Repayment flags and return calculations
└── marts/                            # Aggregated, business-facing output tables
    ├── loans_summary_by_grade.sql    # Portfolio summary grouped by risk grade
    └── schema.yml                    # Tests and documentation for mart models

macros/
└── calculate_debt_to_income_ratio.sql  # Reusable DTI ratio calculation macro
```

## Naming conventions

| Layer         | Pattern                          | Example                              |
|---------------|----------------------------------|--------------------------------------|
| Staging       | `stg_<source>__<entity>.sql`     | `stg_lendingclub__loans.sql`         |
| Intermediate  | `int_<entity>_with_<metric>.sql` | `int_loans_with_payment_metrics.sql` |
| Marts         | `<entity>_<aggregation>.sql`     | `loans_summary_by_grade.sql`         |
| Macros        | `<verb>_<description>.sql`       | `calculate_debt_to_income_ratio.sql` |

**Variable and column naming rules used throughout this project:**

- Use full, descriptive names rather than abbreviations
  (e.g., `funded_loan_amount` instead of `funded_amnt`,
   `annual_interest_rate_pct` instead of `int_rate`).
- Suffix boolean flags with a verb phrase that reads naturally
  (e.g., `is_fully_paid`, `is_charged_off`, `is_late`).
- Suffix percentage columns with `_pct` and ratio columns with `_ratio`
  to make the unit explicit.
- Suffix count columns with `_count` (e.g., `total_loans_count`,
  `open_credit_lines_count`).
- Use `_amount` for monetary values and `_date` for calendar dates.
- Name CTEs after what they contain, not what they do
  (e.g., `loan_counts_and_volumes_by_grade` rather than `step_1`).

## Getting started

```bash
# Install dependencies
pip install dbt-postgres   # or dbt-snowflake / dbt-bigquery as appropriate

# Configure your warehouse connection in ~/.dbt/profiles.yml

# Run all models
dbt run

# Test all models
dbt test

# Generate and serve documentation
dbt docs generate && dbt docs serve
```

## Data source

Raw data is loaded from the
[Lending Club loan statistics dataset](https://www.lendingclub.com/info/download-data.action)
into the `raw.loan_applications` table.
