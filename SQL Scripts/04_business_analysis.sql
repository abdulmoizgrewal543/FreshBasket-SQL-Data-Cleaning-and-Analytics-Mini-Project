-- Monthly trend for 2026: net revenue, delivered orders, and cancellation rate per month. Show the month name, but make sure the months appear in calendar order, not alphabetical order.
SELECT SUM(CASE
               WHEN status = 'Delivered' THEN net_amount
               ELSE 0
           END) AS net_revenue,
       SUM(CASE
               WHEN status = 'Delivered' THEN 1
               ELSE 0
           END) AS delivered_orders,
           (SUM(CASE
                    WHEN status = 'Cancelled' THEN 1
                    ELSE 0
               END) / COUNT(*)) AS cancellation_rate,
               DATENAME(MONTH,order_date) AS month_name
FROM orders_clean
GROUP BY DATENAME(MONTH,order_date),
         DATEPART(MONTH,order_date)
ORDER BY DATEPART(MONTH,order_date) ASC

-- By city: net revenue, average order value, average delivery days and the on-time percentage. Which city is slowest?
SELECT city ,
       SUM(CASE
                WHEN oc.status = 'Delivered' THEN net_amount
                ELSE 0
           END) AS net_revenue,
        AVG(CASE
                WHEN oc.status = 'Delivered' THEN order_total
                ELSE NULL
            END) AS average_order_value,
            AVG(oc.days_between_order_delivery) AS average_delivery_days,
            ROUND(SUM(CASE
            WHEN oc.status = 'Delivered'
             AND oc.order_delivery_performance = 'On Time'
            THEN 1
            ELSE 0
        END) * 100.0
        /
    NULLIF(SUM(CASE
                   WHEN oc.status = 'Delivered' THEN 1
                   ELSE 0
               END), 0),2) AS on_time_percentage
FROM customers_clean AS cc
LEFT JOIN orders_clean AS oc
ON cc.customer_id = oc.customer_id
GROUP BY cc.city
ORDER BY on_time_percentage ASC
         
-- By payment method: the cancellation rate for each. Use conditional aggregation ( SUM(CASE ...) ). What would you tell the business?
SELECT payment_method,
           ROUND((SUM(CASE
               WHEN status = 'Cancelled' THEN 1
               ELSE 0
           END) * 100.0 /
           COUNT(status)),2) AS cancellation_rate
FROM orders_clean
GROUP BY payment_method  --I would like to inform the business to make a confirmation call to the customers how use cash on delivery option to reconfirm their order as most of them cancel it

-- Day of the week: which weekday gets the most orders, shown in weekday order?
SELECT DATENAME(WEEKDAY,order_date) AS week_day,
       COUNT(*) AS total_orders
FROM orders_clean
GROUP BY DATENAME(WEEKDAY,order_date)
ORDER BY total_orders DESC

-- Price per item for each order, protected against division by zero. Which cities have the highest average price per item?
SELECT order_id,
       ROUND(order_total/NULLIF(items,0),2) AS price_per_item
FROM orders_clean
SELECT cc.city,
       (ROUND(SUM(oc.order_total)/SUM(oc.items),2)) AS price_per_item
FROM customers_clean AS cc
LEFT JOIN orders_clean AS oc
ON cc.customer_id = oc.customer_id
GROUP BY cc.city
ORDER BY price_per_item DESC -- Rawalpindi have hihest price average per item

-- Support tickets (use tickets_clean): average resolution time in hours by category (closed tickets only), the number of tickets still open and how many hours each has been open as of the as-of date. Then compare AVG(rating) with the average when missing ratings are treated as 0. Which one answers “how happy are customers?”, and why?
SELECT category,
       AVG(resolution_hours) AS average_resolution_hours
FROM tickets_clean
GROUP BY category
SELECT SUM(CASE
                WHEN closed_at IS NULL THEN 1
                ELSE 0
           END) AS number_of_tickets_opened
FROM tickets_clean
SELECT ticket_id,
       DATEDIFF(HOUR,opented_at,'2026-12-01')AS resolution_hours_opened_tickets
FROM tickets_clean 
WHERE closed_at IS NULL
SELECT AVG(rating) AS average_rating_with_null,
      AVG(COALESCE(rating,0)) AS avergae_rating_considering_null_as_zero
FROM tickets_clean
-- AVG(rating) AS average_rating_with_null answers that customers are more happy beacuse it ignores the customers who prefrered not to rate and we do not know their ratings

-- Win-back list: Gold and Silver customers who have not ordered for more than 60 days. Show name, city, phone, email and days since the last order. This is the list marketing would use tomorrow
SELECT cs.full_name,
       cs.city,
       cc.phone,
       cc.email,
       cs.days_since_last_order
FROM customer_summary AS cs
LEFT JOIN customers_clean AS cc
ON cc.customer_id = cs.customer_id
WHERE days_since_last_order > 60 AND tier in ('Gold','Silver')

--  Stretch: do tickets about late delivery come mostly from orders that really were late? Join the tickets to the orders and look at the share. Not every ticket has an order.
SELECT tc.category ,
       oc.order_delivery_performance
FROM tickets_clean as tc
LEFT JOIN orders_clean AS oc
ON tc.order_id = oc.order_id
WHERE tc.category = 'Late Delivery' -- No it does not
