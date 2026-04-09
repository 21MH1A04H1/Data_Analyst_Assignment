-- Q1: Last booked room for every user
SELECT user_id, room_no
FROM (
    SELECT user_id, room_no,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) as rnk
    FROM bookings
) WHERE rnk = 1;

-- Q2: Total billing for Nov 2021
SELECT b.booking_id, SUM(bc.item_quantity * i.item_rate) as total_billing
FROM bookings b
JOIN booking_commercials bc ON b.booking_id = bc.booking_id
JOIN items i ON bc.item_id = i.item_id
WHERE strftime('%Y-%m', b.booking_date) = '2021-11'
GROUP BY b.booking_id;

-- Q3: Oct 2021 bills > 1000
SELECT bc.bill_id, SUM(bc.item_quantity * i.item_rate) as bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE strftime('%Y-%m', bc.bill_date) = '2021-10'
GROUP BY bc.bill_id
HAVING bill_amount > 1000;

-- Q4: Most and Least ordered items per month (2021)
WITH MonthlyStats AS (
    SELECT strftime('%m', bill_date) as month, item_id, SUM(item_quantity) as qty
    FROM booking_commercials
    WHERE strftime('%Y', bill_date) = '2021'
    GROUP BY month, item_id
)
SELECT month, item_id, qty,
       CASE 
           WHEN qty = MAX(qty) OVER (PARTITION BY month) THEN 'Most Ordered'
           WHEN qty = MIN(qty) OVER (PARTITION BY month) THEN 'Least Ordered'
       END as status
FROM MonthlyStats;

-- Q5: Customers with 2nd highest bill value per month (2021)
SELECT month, user_id, total_bill
FROM (
    SELECT strftime('%m', bc.bill_date) as month, b.user_id,
           SUM(bc.item_quantity * i.item_rate) as total_bill,
           DENSE_RANK() OVER (PARTITION BY strftime('%m', bc.bill_date) ORDER BY SUM(bc.item_quantity * i.item_rate) DESC) as rnk
    FROM bookings b
    JOIN booking_commercials bc ON b.booking_id = bc.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE strftime('%Y', bc.bill_date) = '2021'
    GROUP BY month, b.user_id
) WHERE rnk = 2;