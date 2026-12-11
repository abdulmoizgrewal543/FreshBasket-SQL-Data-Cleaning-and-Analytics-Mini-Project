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
                               
