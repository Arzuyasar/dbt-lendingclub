/*
  Staging model for Lending Club loan applications.

  Selects and renames raw source columns to follow consistent, descriptive
  naming conventions used throughout this project. Light transformations
  are applied to normalize data types and parse date strings.

  Source: raw.loan_applications
*/

with raw_loan_applications as (

    select * from {{ source('lendingclub', 'loan_applications') }}

),

loan_applications_with_clean_types as (

    select
        -- Identifiers
        id                                          as loan_id,

        -- Loan terms
        loan_amnt                                   as requested_loan_amount,
        funded_amnt                                 as funded_loan_amount,
        replace(trim(term), ' months', '')::int     as loan_term_months,
        replace(trim(int_rate), '%', '')::numeric   as annual_interest_rate_pct,
        installment                                 as monthly_installment_amount,

        -- Risk grading
        grade                                       as loan_risk_grade,
        sub_grade                                   as loan_risk_sub_grade,

        -- Borrower employment information
        emp_title                                   as borrower_employment_title,
        emp_length                                  as borrower_employment_length,

        -- Borrower financial profile
        home_ownership                              as borrower_home_ownership_status,
        annual_inc                                  as borrower_annual_income,
        verification_status                         as income_verification_status,
        dti                                         as borrower_debt_to_income_ratio,

        -- Derogatory marks
        delinq_2yrs                                 as delinquencies_in_last_2_years,
        pub_rec                                     as public_derogatory_records_count,

        -- Credit utilization
        open_acc                                    as open_credit_lines_count,
        total_acc                                   as total_credit_lines_count,
        revol_bal                                   as revolving_credit_balance,
        replace(trim(revol_util), '%', '')::numeric as revolving_credit_utilization_pct,

        -- Loan purpose and geography
        purpose                                     as loan_purpose_category,
        addr_state                                  as borrower_state_code,

        -- Loan status and dates
        loan_status                                 as current_loan_status,
        to_date(issue_d, 'Mon-YYYY')                as loan_issue_date,
        to_date(earliest_cr_line, 'Mon-YYYY')       as earliest_credit_line_date,
        to_date(last_pymnt_d, 'Mon-YYYY')           as last_payment_date,

        -- Repayment amounts
        total_pymnt                                 as total_payment_received,
        total_rec_prncp                             as total_principal_received,
        total_rec_int                               as total_interest_received,
        recoveries                                  as post_chargeoff_recovery_amount,
        last_pymnt_amnt                             as last_payment_amount

    from raw_loan_applications

)

select * from loan_applications_with_clean_types
