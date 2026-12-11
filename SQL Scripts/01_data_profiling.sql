-- How many rows does each table hold? How many customers have never placed an order?
SELECT COUNT(*) AS raw_customers_rowcount
FROM dbo.raw_customers
SELECT COUNT(*) AS raw_orders_rowcount
FROM raw_orders
SELECT COUNT(*) AS raw_orders_rowcount
FROM raw_tickets
SELECT COUNT(*)
SELECT COUNT(rc.customer_id) AS customer_count_zero_orders
FROM dbo.raw_customers AS rc
LEFT JOIN dbo.raw_orders as ro
ON rc.customer_id = ro.customer_id
WHERE ro.order_id IS NULL

-- How many customers have a first name or last name with extra spaces at the start or end?
SELECT COUNT(*) AS count_customers_having_names_with_extra_spaces
FROM dbo.raw_customers
WHERE DATALENGTH(first_name) != DATALENGTH(TRIM(first_name)) OR DATALENGTH(last_name) != DATALENGTH(TRIM(last_name)) 

-- In referral_code and email  , how many values are NULL, how many are an empty string and how many are just blank spaces? SQL Server ignores trailing spaces when comparing text, so '' and ' ' can look equal. Find a way to tell them apart.
SELECT COUNT(*) AS count_referralcode_with_nullvalues
FROM dbo.raw_customers
WHERE referral_code IS NULL
SELECT COUNT(*) AS count_referral_code_with_emptystrings
FROM dbo.raw_customers
WHERE DATALENGTH(referral_code) = 0
SELECT COUNT(*) AS count_referral_code_with_blackspaces
FROM dbo.raw_customers
WHERE DATALENGTH(TRIM(referral_code)) = 0 AND DATALENGTH(referral_code) != 0
SELECT COUNT(*) AS count_email_with_nullvalues
FROM dbo.raw_customers
WHERE email IS NULL
SELECT COUNT(*) AS count_email_with_emptystrings
FROM dbo.raw_customers
WHERE DATALENGTH(email) = 0
SELECT COUNT(*) AS count_email_with_blackspaces
FROM dbo.raw_customers
WHERE DATALENGTH(TRIM(email)) = 0 AND DATALENGTH(email) != 0

-- List every distinct payment_method and status exactly as stored, with the number of rows for each.
SELECT DISTINCT payment_method,
                COUNT(*) AS count_payment_used
FROM dbo.raw_orders
GROUP BY payment_method
SELECT DISTINCT status,
                COUNT(*) AS count_orderstatus
FROM dbo.raw_orders
GROUP BY status

-- How many order_date , delivery_date , birth_date and signup_date values are not valid dates? Remember that NULL is not an invalid date.
SELECT SUM(CASE
               WHEN (order_date IS NOT NULL AND ISDATE(order_date) = 0) THEN 1
               ELSE 0
           END) AS count_invalid_order_date ,
        SUM(CASE
                WHEN (delivery_date IS NOT NULL AND ISDATE(delivery_date)= 0 )THEN 1
                ELSE 0
            END) AS count_invalid_delivery_date
FROM dbo.raw_orders
SELECT SUM(CASE
               WHEN (birth_date IS NOT NULL AND ISDATE(birth_date) = 0 ) THEN 1
               ELSE 0
           END) AS count_invalid_birth_date,
        SUM(CASE
               WHEN (signup_date IS NOT NULL AND ISDATE(signup_date) = 0 ) THEN 1
               ELSE 0
            END) AS count_invalid_signup_date
FROM dbo.raw_customers


-- How many orders have negative or zero item counts? Show a few.
SELECT COUNT(items) AS count_invalid_itemcounts
FROM dbo.raw_orders
WHERE items <= 0
SELECT TOP 5 items
FROM dbo.raw_orders 
WHERE items <= 0

-- How many emails contain no @ ?
SELECT COUNT(*) AS count_email_with_no_@
FROM dbo.raw_customers
WHERE email NOT LIKE '%@%'
