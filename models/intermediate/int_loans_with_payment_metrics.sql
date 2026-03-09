/*
  Intermediate model: loans enriched with derived payment performance metrics.

  Builds on the staged loan data by computing additional fields that describe
  each loan's repayment health and financial outcome. These derived metrics
  are reused across multiple downstream mart models.

  Source: stg_lendingclub__loans
*/

with staged_loans as (

    select * from {{ ref('stg_lendingclub__loans') }}

),

loans_with_repayment_status_flags as (

    select
        *,

        -- Classify each loan's final outcome into a mutually exclusive status
        case
            when current_loan_status = 'Fully Paid'   then 'fully_paid'
            when current_loan_status = 'Charged Off'  then 'charged_off'
            when current_loan_status = 'Default'      then 'defaulted'
            when current_loan_status like 'Late%'     then 'late'
            when current_loan_status = 'Current'      then 'current'
            else 'other'
        end as repayment_outcome_category,

        -- Boolean flags for quick filtering
        current_loan_status = 'Fully Paid'  as is_fully_paid,
        current_loan_status = 'Charged Off' as is_charged_off,
        current_loan_status like 'Late%'    as is_late

    from staged_loans

),

loans_with_payment_metrics as (

    select
        *,

        -- How much of the principal the borrower has repaid (0.0 to 1.0)
        case
            when funded_loan_amount > 0
                then total_principal_received / funded_loan_amount
            else null
        end as principal_repayment_ratio,

        -- Net return on the loan: interest earned minus any unrecovered principal
        (total_interest_received + post_chargeoff_recovery_amount)
            - (funded_loan_amount - total_principal_received)
            as net_return_amount,

        -- The total outstanding balance still owed by the borrower
        funded_loan_amount - total_principal_received
            as outstanding_principal_balance,

        -- Years since the loan was issued (used for cohort and vintage analysis)
        date_part('year', age(loan_issue_date))
            as years_since_loan_issuance,

        -- Length of the borrower's credit history in years at the time of issuance
        case
            when earliest_credit_line_date is not null and loan_issue_date is not null
                then date_part(
                    'year',
                    age(loan_issue_date, earliest_credit_line_date)
                )
            else null
        end as borrower_credit_history_length_years

    from loans_with_repayment_status_flags

)

select * from loans_with_payment_metrics
