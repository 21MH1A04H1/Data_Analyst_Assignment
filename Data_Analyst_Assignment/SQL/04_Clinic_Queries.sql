-- Q1: Revenue per sales channel (2021)
SELECT sales_channel, SUM(amount) as revenue
FROM clinic_sales
WHERE strftime('%Y', datetime) = '2021'
GROUP BY sales_channel;

-- Q2: Top 10 most valuable customers (2021)
SELECT uid, SUM(amount) as total_spent
FROM clinic_sales
WHERE strftime('%Y', datetime) = '2021'
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- Q3: Month-wise Revenue, Expense, Profit, and Status (2021)
SELECT 
    s.month, 
    s.rev as revenue, 
    IFNULL(e.exp, 0) as expense, 
    (s.rev - IFNULL(e.exp, 0)) as profit,
    CASE WHEN (s.rev - IFNULL(e.exp, 0)) > 0 THEN 'Profitable' ELSE 'Not-profitable' END as status
FROM (
    SELECT strftime('%m', datetime) as month, SUM(amount) as rev
    FROM clinic_sales WHERE strftime('%Y', datetime) = '2021' GROUP BY month
) s
LEFT JOIN (
    SELECT strftime('%m', datetime) as month, SUM(amount) as exp
    FROM expenses WHERE strftime('%Y', datetime) = '2021' GROUP BY month
) e ON s.month = e.month;

-- Q4: Most profitable clinic per city per month (2021)
SELECT city, month, clinic_name, max_profit
FROM (
    SELECT c.city, strftime('%m', s.datetime) as month, c.clinic_name, SUM(s.amount) as max_profit,
           ROW_NUMBER() OVER (PARTITION BY c.city, strftime('%m', s.datetime) ORDER BY SUM(s.amount) DESC) as rnk
    FROM clinic_sales s
    JOIN clinics c ON s.cid = c.cid
    WHERE strftime('%Y', s.datetime) = '2021'
    GROUP BY c.city, month, c.clinic_name
) WHERE rnk = 1;

-- Q5: Second least profitable clinic per state per month (2021)
SELECT state, month, clinic_name
FROM (
    SELECT c.state, strftime('%m', s.datetime) as month, c.clinic_name,
           DENSE_RANK() OVER (PARTITION BY c.state, strftime('%m', s.datetime) ORDER BY SUM(s.amount) ASC) as rnk
    FROM clinic_sales s
    JOIN clinics c ON s.cid = c.cid
    WHERE strftime('%Y', s.datetime) = '2021'
    GROUP BY c.state, month, c.clinic_name
) WHERE rnk = 2;