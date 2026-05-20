USE DATABASE PIPELINE_DB;
USE SCHEMA PUBLIC;

CREATE OR REPLACE STAGE my_s3_stage
URL='s3://harsini-etl-project/'

CREDENTIALS=(
AWS_KEY_ID='REDACTED
',
AWS_SECRET_KEY='REDACTED'
);

LIST @my_s3_stage;

CREATE OR REPLACE TABLE customers_raw (
    data VARIANT
);

COPY INTO customers_raw
FROM @my_s3_stage/bronze/customers/BATCH_001/
FILE_FORMAT = (TYPE = JSON);

CREATE OR REPLACE TABLE customers_clean AS
SELECT
    value:customer_id::INT AS customer_id,
    value:first_name::STRING AS first_name,
    value:last_name::STRING AS last_name,
    value:email::STRING AS email,
    value:phone::STRING AS phone,
    value:city::STRING AS city
FROM customers_raw,
LATERAL FLATTEN(input => data);

CREATE OR REPLACE TABLE accounts_raw (
    data VARIANT
);

COPY INTO accounts_raw
FROM @my_s3_stage/bronze/accounts/BATCH_001/
FILE_FORMAT = (TYPE = JSON);

CREATE OR REPLACE TABLE accounts_clean AS
SELECT
    value:account_id::INT AS account_id,
    value:customer_id::INT AS customer_id,
    value:account_type::STRING AS account_type,
    value:balance::FLOAT AS balance,
    value:branch_name::STRING AS branch_name
FROM accounts_raw,
LATERAL FLATTEN(input => data);

CREATE OR REPLACE TABLE transactions_raw (
    data VARIANT
);

COPY INTO transactions_raw
FROM @my_s3_stage/bronze/transactions/BATCH_001/
FILE_FORMAT = (TYPE = JSON);

CREATE OR REPLACE TABLE transactions_clean AS
SELECT
    value:transaction_id::INT AS transaction_id,
    value:account_id::INT AS account_id,
    value:transaction_type::STRING AS transaction_type,
    value:amount::FLOAT AS amount,
    value:transaction_date::DATE AS transaction_date,
    value:balance_after::FLOAT AS balance_after
FROM transactions_raw,
LATERAL FLATTEN(input => data);

CREATE OR REPLACE TABLE loans_raw (
    data VARIANT
);

COPY INTO loans_raw
FROM @my_s3_stage/bronze/loans/BATCH_001/
FILE_FORMAT = (TYPE = JSON);

CREATE OR REPLACE TABLE loans_clean AS
SELECT
    value:loan_id::INT AS loan_id,
    value:customer_id::INT AS customer_id,
    value:loan_type::STRING AS loan_type,
    value:loan_amount::FLOAT AS loan_amount,
    value:interest_rate::FLOAT AS interest_rate,
    value:tenure_months::INT AS tenure_months,
    value:start_date::DATE AS start_date
FROM loans_raw,
LATERAL FLATTEN(input => data);

CREATE OR REPLACE TABLE loan_payments_raw (
    data VARIANT
);

COPY INTO loan_payments_raw
FROM @my_s3_stage/bronze/loan_payments/BATCH_001/
FILE_FORMAT = (TYPE = JSON);

CREATE OR REPLACE TABLE loan_payments_clean AS
SELECT
    value:payment_id::INT AS payment_id,
    value:loan_id::INT AS loan_id,
    value:payment_amount::FLOAT AS payment_amount,
    value:payment_date::DATE AS payment_date,
    value:payment_status::STRING AS payment_status
FROM loan_payments_raw,
LATERAL FLATTEN(input => data);

-- gold layer
CREATE OR REPLACE TABLE customer_financial_summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    a.account_id,
    a.account_type,
    a.balance,
    t.transaction_id,
    t.transaction_type,
    t.amount,
    t.transaction_date,
    l.loan_id,
    l.loan_type,
    l.loan_amount,
    l.interest_rate,
    lp.payment_id,
    lp.payment_amount,
    lp.payment_status
FROM customers_clean c

LEFT JOIN accounts_clean a
ON c.customer_id = a.customer_id

LEFT JOIN transactions_clean t
ON a.account_id = t.account_id

LEFT JOIN loans_clean l
ON c.customer_id = l.customer_id

LEFT JOIN loan_payments_clean lp
ON l.loan_id = lp.loan_id;