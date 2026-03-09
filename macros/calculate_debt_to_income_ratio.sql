/*
  Macro: calculate_debt_to_income_ratio

  Computes the debt-to-income (DTI) ratio given a borrower's total monthly
  debt payment amount and their gross monthly income. The ratio is expressed
  as a decimal (e.g., 0.25 represents 25%).

  Arguments:
    total_monthly_debt_payment_amount  -- sum of all recurring monthly debt obligations
    gross_monthly_income_amount        -- borrower's total monthly pre-tax income

  Returns:
    Decimal DTI ratio, or NULL when gross_monthly_income_amount is zero or NULL
    to prevent division-by-zero errors.

  Usage example:
    {{ calculate_debt_to_income_ratio(
        total_monthly_debt_payment_amount = 'monthly_debt_payments',
        gross_monthly_income_amount       = 'monthly_income'
    ) }}
*/

{% macro calculate_debt_to_income_ratio(
    total_monthly_debt_payment_amount,
    gross_monthly_income_amount
) %}

    case
        when {{ gross_monthly_income_amount }} is null
            or {{ gross_monthly_income_amount }} = 0
            then null
        else
            {{ total_monthly_debt_payment_amount }}::numeric
                / {{ gross_monthly_income_amount }}::numeric
    end

{% endmacro %}
