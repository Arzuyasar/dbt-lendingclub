/*
  Mart model: loan portfolio performance summary grouped by risk grade.

  Aggregates loan-level data from the intermediate model to produce a
  portfolio-level summary for each Lending Club risk grade (A through G).
  This model is the primary source for risk-grade performance dashboards
  and reports.

  Source: int_loans_with_payment_metrics
*/

with loans_with_payment_metrics as (

    select * from {{ ref('int_loans_with_payment_metrics') }}

),

loan_counts_and_volumes_by_grade as (

    select
        loan_risk_grade,
        count(*)                            as total_loans_count,
        sum(funded_loan_amount)             as total_funded_amount,
        avg(funded_loan_amount)             as average_funded_amount,
        avg(annual_interest_rate_pct)       as average_interest_rate_pct,
        avg(loan_term_months)               as average_loan_term_months,
        avg(borrower_debt_to_income_ratio)  as average_debt_to_income_ratio

    from loans_with_payment_metrics
    group by loan_risk_grade

),

repayment_outcomes_by_grade as (

    select
        loan_risk_grade,
        sum(case when is_fully_paid   then 1 else 0 end) as fully_paid_loans_count,
        sum(case when is_charged_off  then 1 else 0 end) as charged_off_loans_count,
        sum(case when is_late         then 1 else 0 end) as late_loans_count,

        -- Charge-off rate: share of loans that were never fully repaid
        avg(case when is_charged_off  then 1.0 else 0.0 end) as charge_off_rate,

        -- Average recovery from post-charge-off collections
        avg(
            case when is_charged_off
                then post_chargeoff_recovery_amount
                else null
            end
        ) as average_chargeoff_recovery_amount,

        avg(net_return_amount)              as average_net_return_per_loan,
        avg(principal_repayment_ratio)      as average_principal_repayment_ratio

    from loans_with_payment_metrics
    group by loan_risk_grade

),

grade_performance_summary as (

    select
        loan_counts_and_volumes_by_grade.loan_risk_grade,

        -- Volume metrics
        loan_counts_and_volumes_by_grade.total_loans_count,
        loan_counts_and_volumes_by_grade.total_funded_amount,
        loan_counts_and_volumes_by_grade.average_funded_amount,

        -- Loan terms
        loan_counts_and_volumes_by_grade.average_interest_rate_pct,
        loan_counts_and_volumes_by_grade.average_loan_term_months,
        loan_counts_and_volumes_by_grade.average_debt_to_income_ratio,

        -- Repayment outcomes
        repayment_outcomes_by_grade.fully_paid_loans_count,
        repayment_outcomes_by_grade.charged_off_loans_count,
        repayment_outcomes_by_grade.late_loans_count,
        repayment_outcomes_by_grade.charge_off_rate,
        repayment_outcomes_by_grade.average_chargeoff_recovery_amount,

        -- Return metrics
        repayment_outcomes_by_grade.average_net_return_per_loan,
        repayment_outcomes_by_grade.average_principal_repayment_ratio

    from loan_counts_and_volumes_by_grade
    inner join repayment_outcomes_by_grade
        on loan_counts_and_volumes_by_grade.loan_risk_grade
            = repayment_outcomes_by_grade.loan_risk_grade

)

select * from grade_performance_summary
order by loan_risk_grade
