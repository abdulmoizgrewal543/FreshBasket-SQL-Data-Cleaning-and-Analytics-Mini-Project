-- How many rows does each table hold? How many customers have never placed an order?
SELECT COUNT(*) AS raw_customers_rowcount
FROM dbo.raw_customers
SELECT COUNT(*) AS raw_orders_rowcount
FROM raw_orders
SELECT COUNT(*) AS raw_orders_rowcount
FROM raw_tickets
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

-- Tickets: list every distinct category exactly as stored. How many tickets have a rating outside 1 to 5, a closed time earlier than the opened time, or an order_id that does not exist in raw_orders ? Which tickets look like duplicates?
SELECT DISTINCT category AS distinct_category
FROM dbo.raw_tickets
SELECT COUNT(*) AS count_tickets_with_rating_outside_1_to_5
FROM dbo.raw_tickets
WHERE rating NOT BETWEEN 1 AND 5 
SELECT COUNT(*) AS count_tickets_where_closedtime_is_earlier_than_openedtime
FROM dbo.raw_tickets
WHERE closed_at < opened_at
SELECT rt.order_id , ro.order_id
FROM dbo.raw_tickets as rt
LEFT JOIN dbo.raw_orders as ro
ON rt.order_id = ro.order_id
WHERE rt.order_id IS NOT NULL AND ro.order_id IS NULL
SELECT *
SELECT ticket_id,
       COUNT(*) AS count_tickets
FROM dbo.raw_tickets
GROUP BY ticket_id
HAVING COUNT(*) > 1
