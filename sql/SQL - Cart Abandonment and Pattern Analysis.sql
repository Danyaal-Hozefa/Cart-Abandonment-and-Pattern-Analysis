create database KARTIFY_ANALYSIS;


/*
KARTIFY - SQL BUSINESS ANALYSIS
Project: Cart Abandonment and Pattern Analysis
Database: Kartify | MySQL 8.0

Open this file in MySQL Workbench and execute one query at a time.
Business insights below are based on the supplied Kartify dataset.
The dataset is synthetic; findings describe this dataset only.
*/

USE KARTIFY_ANALYSIS;


/* ============================================================
   SECTION 1: CHECKOUT BEHAVIOUR ANALYSIS
   ============================================================ */

/*
QUESTION 1:
How many unique customers performed each checkout activity?

BUSINESS INSIGHT:
Product additions involved the most customers (50,328), while payment failures involved 3,515.
Customer participation fell to 39,606 at checkout initiation and 24,368 at order completion, highlighting substantial drop-off across the journey.
*/
SELECT
    event_name,
    COUNT(DISTINCT customer_id) AS total_customers
FROM fact_checkout_events
WHERE customer_id <> 'ANONYMOUS'
GROUP BY event_name
ORDER BY total_customers DESC;


/*
QUESTION 2:
How many website sessions came from each device?

BUSINESS INSIGHT:
Mobile generated the largest share of sessions (154,305), far exceeding Desktop (55,458) and Tablet (7,213).
This makes mobile the primary traffic source and the most important device experience to monitor.
*/
SELECT
    device_type,
    COUNT(*) AS total_sessions
FROM dim_sessions
GROUP BY device_type
ORDER BY total_sessions DESC;


/*
QUESTION 3:
Which devices generated the most checkout sessions?

BUSINESS INSIGHT:
Mobile generated the most checkout sessions (78,978), compared with Desktop (28,289) and Tablet (3,937).
Mobile therefore dominates both overall traffic and checkout activity, so checkout friction on mobile could affect a large share of customers.
*/
SELECT
    s.device_type,
    COUNT(DISTINCT e.session_id) AS checkout_sessions
FROM dim_sessions AS s
INNER JOIN fact_checkout_events AS e
    ON s.session_id = e.session_id
WHERE e.event_name = 'checkout_initiated'
GROUP BY s.device_type
ORDER BY checkout_sessions DESC;


/* ============================================================
   SECTION 2: PAYMENT ANALYSIS
   ============================================================ */

/*
QUESTION 4:
How many payment attempts were made using each payment method?

BUSINESS INSIGHT:
UPI was used most frequently with 25,218 attempts, substantially ahead of COD (9,881) and Credit Card (6,190).
Gift Card had the fewest attempts (964), showing that payment activity is heavily concentrated in UPI.
*/
SELECT
    payment_method,
    COUNT(*) AS total_attempts
FROM fact_payment_attempts
GROUP BY payment_method
ORDER BY total_attempts DESC;


/*
QUESTION 5:
Which payment methods have the highest failure rates?

BUSINESS INSIGHT:
COD recorded a 100% failure rate across 100 eligible attempts; among the larger payment groups, Debit Card had the highest rate (16.55%).
Gift Card had the lowest failure rate (2.59%), while UPI's rate was 7.58% despite having the highest attempt volume.
*/
SELECT
    payment_method,
    COUNT(*) AS eligible_attempts,
    SUM(
        CASE
            WHEN LOWER(payment_status) = 'failed' THEN 1
            ELSE 0
        END
    ) AS failed_attempts,
    ROUND(
        SUM(
            CASE
                WHEN LOWER(payment_status) = 'failed' THEN 1
                ELSE 0
            END
        ) / COUNT(*) * 100,
        2
    ) AS failure_rate_percent
FROM fact_payment_attempts
WHERE LOWER(payment_status) <> 'pending'
GROUP BY payment_method
ORDER BY failure_rate_percent DESC;


/*
QUESTION 6:
What is the breakdown of successful, failed and pending payment attempts?

BUSINESS INSIGHT:
There were 38,408 successful attempts, compared with 9,781 pending and 4,155 failed attempts.
Successful payments dominate the results, but the combined pending and failed volume represents a meaningful group of attempts that did not record success.
*/
SELECT
    payment_status,
    COUNT(*) AS total_attempts
FROM fact_payment_attempts
GROUP BY payment_status
ORDER BY total_attempts DESC;


/*
QUESTION 7:
Which sessions had more than one payment attempt?

BUSINESS INSIGHT:
A total of 1,973 sessions had multiple payment attempts, and the highest retry count was three attempts in a session.
These repeat attempts identify customers who needed more than one try to complete payment and may point to payment friction.
*/
SELECT
    session_id,
    COUNT(*) AS total_attempts
FROM fact_payment_attempts
GROUP BY session_id
HAVING COUNT(*) > 1
ORDER BY total_attempts DESC;


/* ============================================================
   SECTION 3: PRODUCT AND CART ANALYSIS
   ============================================================ */

/*
QUESTION 8:
Which product categories generated the highest cart value?

BUSINESS INSIGHT:
Fashion generated the highest active cart value (INR 151.10 million), followed by Electronics (INR 122.12 million).
Grocery recorded the lowest value (INR 32.15 million), so active cart value is concentrated more heavily in Fashion and Electronics.
*/
SELECT
    p.category,
    ROUND(SUM(c.line_total), 2) AS total_cart_value
FROM fact_cart_items AS c
INNER JOIN dim_products AS p
    ON c.product_id = p.product_id
WHERE c.item_status = 'Active'
GROUP BY p.category
ORDER BY total_cart_value DESC;


/*
QUESTION 9:
Which products were added to carts most frequently?

BUSINESS INSIGHT:
SpiceTrail Breakfast Cereal - Whole Grain led active-cart quantity with 29,572 units, followed by Rosewater Co Eyeliner - Rose (19,038).
The leading product attracted substantially more cart quantity than the second-ranked item, making it a standout product for cart interest.
*/
SELECT
    p.product_name,
    SUM(c.quantity) AS total_quantity
FROM fact_cart_items AS c
INNER JOIN dim_products AS p
    ON c.product_id = p.product_id
WHERE c.item_status = 'Active'
GROUP BY p.product_name
ORDER BY total_quantity DESC
LIMIT 10;


/* ============================================================
   SECTION 4: TIME-BASED CHECKOUT ANALYSIS
   ============================================================ */

/*
QUESTION 10:
During which hours did customers initiate checkout most frequently?

BUSINESS INSIGHT:
9 PM (21:00 IST) was the busiest checkout hour with 9,194 sessions, followed by 8 PM with 8,660.
Checkout activity was strongest in the evening, suggesting that this is the key time window for monitoring checkout performance and support.
*/
SELECT
    HOUR(event_timestamp_ist) AS checkout_hour,
    COUNT(DISTINCT session_id) AS total_sessions
FROM fact_checkout_events
WHERE event_name = 'checkout_initiated'
GROUP BY HOUR(event_timestamp_ist)
ORDER BY total_sessions DESC;


/*
QUESTION 11:
Which days of the week had the highest checkout activity?

BUSINESS INSIGHT:
Saturday recorded the highest checkout activity with 17,029 sessions, while Tuesday had the lowest with 14,865.
The weekend peak suggests stronger checkout engagement on Saturday, although activity remains relatively distributed across the week.
*/
SELECT
    DAYNAME(event_timestamp_ist) AS day_name,
    COUNT(DISTINCT session_id) AS total_sessions
FROM fact_checkout_events
WHERE event_name = 'checkout_initiated'
GROUP BY DAYNAME(event_timestamp_ist)
ORDER BY total_sessions DESC;


/* ============================================================
   SECTION 5: ORDER AND CUSTOMER ANALYSIS
   ============================================================ */

/*
QUESTION 12:
How many orders were recorded under each order status?

BUSINESS INSIGHT:
Delivered orders dominated the dataset with 39,315 orders, far exceeding Returned (3,893) and Cancelled (3,307).
The large delivered-order count indicates that most recorded orders reached delivery, while returns and cancellations form much smaller groups.
*/
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM fact_orders
GROUP BY order_status
ORDER BY total_orders DESC;


/*
QUESTION 13:
Which customer segments have the most customers?

BUSINESS INSIGHT:
Value Seeker was the largest segment with 34,252 customers, closely followed by Regular customers (33,372).
Premium customers formed the smallest segment with 7,376, meaning the customer base is concentrated in Value Seeker and Regular segments.
*/
SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM dim_customers
GROUP BY customer_segment
ORDER BY total_customers DESC;


/*
QUESTION 14:
How much order revenue was generated each month?

BUSINESS INSIGHT:
October 2025 generated the highest net order revenue at INR 15.92 million, while January 2026 was the lowest at INR 0.30 million.
January 2026 appears to be a partial period in the dataset, so it should not be compared directly with complete months; among the full 2025 months, October was strongest and February was weakest at INR 5.64 million.
*/
SELECT
    DATE_FORMAT(order_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(order_value), 2) AS total_revenue
FROM fact_orders
WHERE is_net_order = 1
GROUP BY DATE_FORMAT(order_timestamp, '%Y-%m')
ORDER BY order_month;


/*
QUESTION 15:
What is the average order value?

BUSINESS INSIGHT:
The average net order value was INR 2,633.36 across 39,770 eligible net orders.
This provides the baseline order value for the dataset; changes in this metric can be assessed alongside order volume to understand revenue movement.
*/
SELECT
    ROUND(AVG(order_value), 2) AS average_order_value
FROM fact_orders
WHERE is_net_order = 1;


/* ============================================================
   END OF KARTIFY SQL BUSINESS ANALYSIS
   Total questions: 15
   ============================================================ */

