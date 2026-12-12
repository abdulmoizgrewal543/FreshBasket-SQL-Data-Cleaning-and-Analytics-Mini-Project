-- Age as of 2026-12-01, exact in completed years. DATEDIFF(year, ...) counts calendar-year boundaries, so a birthday that has not happened yet needs extra logic. Then add an age group: Under 25, 25–34, 35–44, 45 and over, and Unknown when the birth date is missing.
ALTER TABLE customers_clean
ADD Age VARCHAR(15)
GO
UPDATE customers_clean
SET Age = 
           CASE
                WHEN birth_date IS NULL THEN 'Missing'
                WHEN DATEDIFF(YEAR, birth_date, '2026-12-01') < 25 THEN 'Under 25'
                WHEN DATEDIFF(YEAR, birth_date, '2026-12-01') < 35 THEN '25-34'
                WHEN DATEDIFF(YEAR, birth_date, '2026-12-01') < 45 THEN '35-44'
                ELSE '45 and over'
           END 
 
 -- Delivery time: days between order and delivery, plus a label of On time, Late or Not delivered. Find the orders where delivery is dated before the order, count them and decide how to treat them.
 UPDATE orders_clean
 SET deliver_date = order_date,
     order_date = deliver_date
 WHERE deliver_date < order_date

 ALTER TABLE orders_clean
 ADD days_between_order_delivery INT
 GO
 UPDATE orders_clean
 SET days_between_order_delivery = DATEDIFF(DAY,order_date,deliver_date)

 ALTER TABLE orders_clean
 ADD order_delivery_performance VARCHAR(15)
 GO
 UPDATE orders_clean
 SET  order_delivery_performance = CASE
                                  WHEN  days_between_order_delivery <= 3 THEN 'On Time'
                                  WHEN days_between_order_delivery > 3 THEN 'Late'
                                  WHEN days_between_order_delivery IS NULL THEN 'Not Delivered'
                                   END

-- customer_summary : create this table and fill it with one row per customer, including customers with no orders. Columns: customer ID, full name, city, delivered order count, net revenue, first order date, last order date and days since the last order. Add a tier using CASE: Gold at 15,000 or more in net revenue, Silver at 5,000 or more, Bronze above 0, and No orders otherwise.
CREATE TABLE customer_summary(
customer_id INT NOT NULL,
full_name VARCHAR(30),
city VARCHAR(20),
delivered_order_count INT,
net_revenue DECIMAL(10,2),
first_order_date DATE,
last_order_date DATE,
days_since_last_order INT,
tier VARCHAR(15)
CONSTRAINT pk__customer_summary PRIMARY KEY(customer_id)
)

INSERT INTO customer_summary
SELECT cc.customer_id ,
       cc.full_name ,
       cc.city,
       SUM(CASE
               WHEN oc.status = 'Delivered' THEN 1
               ELSE 0
           END) AS delivered_order_count,
        SUM(CASE 
                WHEN oc.status='Delivered' THEN net_amount
                ELSE 0
             END) AS net_revenue,
        MIN(oc.order_date) AS first_order_date,
        MAX(oc.order_date) AS last_order_date,
        DATEDIFF(DAY,MAX(oc.order_date),'2026-12-01') AS days_since_last_order,
        (CASE
             WHEN SUM(CASE 
                WHEN oc.status='Delivered' THEN net_amount
                ELSE 0
             END) >= 15000 THEN 'Gold'
             WHEN SUM(CASE 
                WHEN oc.status='Delivered' THEN net_amount
                ELSE 0
             END) >= 5000 THEN 'Silver'
             WHEN SUM(CASE 
                WHEN oc.status='Delivered' THEN net_amount
                ELSE 0
             END) > 0 THEN 'Bronze'
             ELSE 'No orders'
         END) AS tier
FROM customers_clean AS cc
LEFT JOIN orders_clean AS oc
ON cc.customer_id = oc.customer_id
GROUP BY cc.customer_id ,
       cc.full_name ,
       cc.city

-- Reachability: build a list of customers who can be contacted by a valid email or a valid phone. Then find the customers who have neither. A valid email contains an @ .
SELECT customer_id,
       full_name
FROM customers_clean
WHERE email IS NOT NULL OR phone IS NOT NULL 
SELECT customer_id,
       full_name
FROM customers_clean
WHERE email IS NULL AND phone IS NULL
