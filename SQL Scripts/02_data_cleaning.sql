-- Creating Table customers_clean
CREATE TABLE customers_clean(
  customer_id INT NOT NULL,
  full_name VARCHAR(60),
  email VARCHAR(60),
  phone VARCHAR(25),
  city VARCHAR(30),
  birth_date DATE,
  signup_date DATE,
  loyalty_points INT,
  referral_code VARCHAR(15)
  CONSTRAINT pk__customers_clean PRIMARY KEY(customer_id)
)

-- Cleaning dbo.raw_customers and Loading cleaned data into customers_clean
INSERT INTO customers_clean
SELECT customer_id,
       CONCAT(UPPER(LEFT(TRIM(first_name),1))+LOWER(RIGHT(TRIM(first_name),LEN(TRIM(first_name))-1)),' ',UPPER(LEFT(TRIM(last_name),1))+LOWER(RIGHT(TRIM(last_name),LEN(TRIM(last_name))-1))) AS full_name,
       (CASE
           WHEN TRIM(email) = '' THEN NULL
           WHEN TRIM(email) NOT LIKE '%@%' THEN NULL
           ELSE LOWER(TRIM(email))
       END) AS email,
       (CASE 
           WHEN LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone,'+92','0'),' ',''),'-',''),'(',''),')','')) != 11 THEN NULL
           ELSE REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(phone,'+92','0'),' ',''),'-',''),'(',''),')','')
       END) AS phone,
       (UPPER(LEFT(TRIM(City),1))+LOWER(RIGHT(TRIM(City),LEN(TRIM(City))-1))) AS City,
       (CASE
           WHEN ISDATE(birth_date) = 0 THEN NULL
           ELSE CAST(birth_date AS DATE)
       END) AS birth_date,
       (CASE
            WHEN ISDATE(signup_date) = 0 THEN NULL
            ELSE CAST(signup_date AS DATE)
        END) AS signup_date,
        loyalty_points,
        (CASE
             WHEN TRIM(referral_code) = '' THEN NULL
             ELSE UPPER(TRIM(referral_code))
        END) AS referral_code
FROM dbo.raw_customers 

-- Creating Table orders_clean
CREATE TABLE orders_clean(
order_id INT NOT NULL,
customer_id INT NOT NULL,
order_date DATE,
deliver_date DATE,
items INT,
order_total DECIMAL(10,2) NOT NULL,
discount DECIMAL(8,2),
net_amount DECIMAL(10,2),
payment_method VARCHAR(25),
status VARCHAR(15)
CONSTRAINT pk__ordes_clean PRIMARY KEY(order_id)
)

-- Cleaning dbo.raw_orders and Loading cleaned data orders_clean
INSERT INTO orders_clean
SELECT order_id,
       customer_id,
       (CASE
            WHEN ISDATE(order_date) = 0 THEN NULL
            ELSE CAST(order_date AS DATE)
        END) AS order_date,
        (CASE
             WHEN ISDATE(delivery_date) = 0 THEN NULL
             ELSE CAST(delivery_date AS DATE)
         END) AS delivery_date,
         (CASE
              WHEN items = 0 THEN NULL
              ELSE ABS(items)
          END) AS items,
          order_total,
          (CASE
               WHEN discount IS NULL THEN 0
               ELSE discount
           END) AS discount,
           order_total - ISNULL(discount, 0) AS net_amount,
           (CASE
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = '' THEN  'Unknown'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Cash on delivery' THEN 'Cash'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Cod' THEN 'Cash'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Debit card' THEN 'Card'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Credit card' THEN 'Card'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Easypaisa' THEN 'Wallet'
                WHEN CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1))) = 'Jazzcash' THEN 'Wallet'
                ELSE CONCAT(UPPER(LEFT(TRIM(payment_method),1)),LOWER(RIGHT(TRIM(payment_method),LEN(TRIM(payment_method))-1)))
            END) AS paymentmethod,
            CONCAT(UPPER(LEFT(TRIM(status),1)),LOWER(RIGHT(TRIM(status),LEN(TRIM(status))-1))) AS status
FROM dbo.raw_orders

-- Create Table tickets_clean
CREATE TABLE tickets_clean(
 ticket_id INT NOT NULL,
 customer_id INT NOT NULL,
 order_id INT,
 opented_at DATETIME2(0) NOT NULL,
 closed_at DATETIME2(0),
 category VARCHAR(20) NOT NULL,
 rating INT,
 resolution_hours INT,
 ticket_status VARCHAR(15)
)

-- Cleaning dbo.raw_tickets and Loading it into tickets_clean
INSERT INTO tickets_clean
SELECT rt.ticket_id,
       rt.customer_id,
       (CASE 
            WHEN ro.order_id IS NULL AND rt.order_id IS NOT NULL THEN NULL
            ELSE rt.order_id
        END) AS order_id,
       rt.opened_at,
       rt.closed_at,
       TRIM(rt.category) AS category,
       (CASE
            WHEN rt.rating NOT BETWEEN 1 AND 5 THEN NULL
            ELSE rt.rating
        END) AS rating ,
        (CASE
             WHEN closed_at < opened_at THEN NULL
             WHEN closed_at IS NULL THEN NULL
             ELSE DATEDIFF(HOUR,opened_at,closed_at)
         END) AS resolution_hours,
         (CASE
              WHEN closed_at IS NULL THEN 'Open'
              ELSE 'Closed'
          END) AS ticket_status
FROM dbo.raw_tickets AS rt
LEFT JOIN dbo.raw_orders AS ro
ON rt.order_id = ro.order_id
