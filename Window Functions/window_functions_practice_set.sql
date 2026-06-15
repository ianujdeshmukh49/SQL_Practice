-- ============================================================
--  WINDOW FUNCTIONS PRACTICE — DuckDB
--  Built for Anuj. Start from top, go level by level.
--  Run in DuckDB CLI: duckdb < window_functions_practice.sql
--  Or paste blocks one by one into DuckDB shell.
-- ============================================================


-- ============================================================
--  DATASET SETUP
--  Company: fictional SaaS called "NovaCo"
--  Tables: employees, sales, orders
--  Real enough to feel like work. Small enough to see results.
-- ============================================================

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS orders;

CREATE TABLE employees (
    emp_id      INTEGER,
    name        VARCHAR,
    department  VARCHAR,
    city        VARCHAR,
    salary      INTEGER,
    joined_date DATE,
    manager_id  INTEGER
);

INSERT INTO employees VALUES
(1,  'Anuj',     'Engineering',  'Pune',      95000,  '2024-08-01', 5),
(2,  'Aditi',    'Engineering',  'Pune',      88000,  '2023-03-15', 5),
(3,  'Rohan',    'Engineering',  'Mumbai',    102000, '2022-06-10', 5),
(4,  'Sneha',    'Marketing',    'Delhi',     72000,  '2023-11-01', 6),
(5,  'Vikram',   'Engineering',  'Pune',      145000, '2020-01-05', NULL),
(6,  'Priya',    'Marketing',    'Delhi',     130000, '2019-07-20', NULL),
(7,  'Karan',    'Marketing',    'Mumbai',    68000,  '2024-01-15', 6),
(8,  'Meera',    'Finance',      'Delhi',     91000,  '2022-09-30', 9),
(9,  'Suresh',   'Finance',      'Mumbai',    120000, '2021-04-12', NULL),
(10, 'Divya',    'Finance',      'Pune',      85000,  '2023-07-07', 9),
(11, 'Rahul',    'Engineering',  'Delhi',     79000,  '2024-03-20', 5),
(12, 'Pooja',    'Marketing',    'Pune',      74000,  '2022-12-01', 6);


CREATE TABLE sales (
    sale_id     INTEGER,
    emp_id      INTEGER,
    sale_date   DATE,
    amount      DECIMAL(10,2),
    product     VARCHAR,
    region      VARCHAR
);

INSERT INTO sales VALUES
(1,  1,  '2024-01-10', 12000.00, 'Pro',      'West'),
(2,  1,  '2024-02-15', 15500.00, 'Enterprise','West'),
(3,  1,  '2024-03-20', 9800.00,  'Pro',      'West'),
(4,  1,  '2024-04-05', 21000.00, 'Enterprise','West'),
(5,  2,  '2024-01-18', 8500.00,  'Starter',  'West'),
(6,  2,  '2024-02-22', 11200.00, 'Pro',      'West'),
(7,  2,  '2024-03-30', 13400.00, 'Pro',      'West'),
(8,  3,  '2024-01-05', 19000.00, 'Enterprise','South'),
(9,  3,  '2024-02-14', 22500.00, 'Enterprise','South'),
(10, 3,  '2024-03-08', 17800.00, 'Pro',      'South'),
(11, 4,  '2024-01-25', 6200.00,  'Starter',  'North'),
(12, 4,  '2024-02-18', 7400.00,  'Starter',  'North'),
(13, 4,  '2024-03-12', 9100.00,  'Pro',      'North'),
(14, 4,  '2024-04-22', 11000.00, 'Pro',      'North'),
(15, 7,  '2024-01-30', 5500.00,  'Starter',  'South'),
(16, 7,  '2024-02-28', 8800.00,  'Pro',      'South'),
(17, 7,  '2024-03-15', 6700.00,  'Starter',  'South'),
(18, 11, '2024-01-12', 14200.00, 'Enterprise','North'),
(19, 11, '2024-02-20', 16800.00, 'Enterprise','North'),
(20, 11, '2024-03-25', 12100.00, 'Pro',      'North'),
(21, 12, '2024-01-08', 7800.00,  'Pro',      'West'),
(22, 12, '2024-02-10', 9300.00,  'Pro',      'West'),
(23, 12, '2024-03-18', 11500.00, 'Enterprise','West'),
(24, 12, '2024-04-30', 13200.00, 'Enterprise','West');


CREATE TABLE orders (
    order_id    INTEGER,
    customer    VARCHAR,
    order_date  DATE,
    amount      DECIMAL(10,2),
    category    VARCHAR,
    status      VARCHAR
);

INSERT INTO orders VALUES
(1,  'TechCorp',   '2024-01-03', 45000.00,  'Software',  'Completed'),
(2,  'MediaHouse', '2024-01-07', 12000.00,  'Services',  'Completed'),
(3,  'TechCorp',   '2024-01-15', 67000.00,  'Hardware',  'Completed'),
(4,  'RetailGiant','2024-01-20', 23000.00,  'Software',  'Completed'),
(5,  'MediaHouse', '2024-02-02', 18500.00,  'Software',  'Completed'),
(6,  'TechCorp',   '2024-02-10', 52000.00,  'Software',  'Completed'),
(7,  'RetailGiant','2024-02-18', 31000.00,  'Services',  'Completed'),
(8,  'FinancePro', '2024-02-25', 41000.00,  'Software',  'Completed'),
(9,  'TechCorp',   '2024-03-05', 88000.00,  'Hardware',  'Completed'),
(10, 'MediaHouse', '2024-03-12', 22000.00,  'Services',  'Completed'),
(11, 'FinancePro', '2024-03-20', 55000.00,  'Software',  'Completed'),
(12, 'RetailGiant','2024-03-28', 19000.00,  'Software',  'Completed'),
(13, 'TechCorp',   '2024-04-04', 73000.00,  'Software',  'Completed'),
(14, 'FinancePro', '2024-04-11', 38000.00,  'Services',  'Completed'),
(15, 'MediaHouse', '2024-04-19', 29000.00,  'Hardware',  'Completed'),
(16, 'RetailGiant','2024-04-26', 44000.00,  'Software',  'Completed');


-- ============================================================
--  LEVEL 1 — EXPLORATORY
--  No PARTITION BY. Whole dataset as one window.
--  Goal: see how window functions work at all.
-- ============================================================

-- L1.1: What is each employee's salary vs the company average?
SELECT
    name,
    department,
    salary,
    AVG(salary) OVER () AS company_avg_salary,
    salary - AVG(salary) OVER () AS diff_from_avg
FROM employees
ORDER BY salary DESC;

-- L1.2: Rank all employees by salary across the entire company
SELECT
    name,
    department,
    salary,
    RANK()        OVER (ORDER BY salary DESC) AS rank,
    DENSE_RANK()  OVER (ORDER BY salary DESC) AS dense_rank,
    ROW_NUMBER()  OVER (ORDER BY salary DESC) AS row_num
FROM employees;

-- L1.3: What % of total salary does each employee take?
SELECT
    name,
    salary,
    SUM(salary) OVER () AS total_salary,
    ROUND(salary * 100.0 / SUM(salary) OVER (), 2) AS pct_of_total
FROM employees
ORDER BY pct_of_total DESC;

-- L1.4: Value functions — first, last, nth salary in the company
SELECT
    name,
    salary,
    FIRST_VALUE(salary) OVER (ORDER BY salary DESC) AS highest_salary,
    LAST_VALUE(salary)  OVER (ORDER BY salary DESC
                               ROWS BETWEEN UNBOUNDED PRECEDING
                                        AND UNBOUNDED FOLLOWING) AS lowest_salary,
    NTH_VALUE(salary, 3) OVER (ORDER BY salary DESC
                                ROWS BETWEEN UNBOUNDED PRECEDING
                                         AND UNBOUNDED FOLLOWING) AS third_highest
FROM employees;


-- ============================================================
--  LEVEL 2 — PARTITION BY
--  Window per department. See ranking within groups.
-- ============================================================

-- L2.1: Rank employees within their department by salary
SELECT
    name,
    department,
    salary,
    RANK()       OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_dense_rank
FROM employees
ORDER BY department, dept_rank;

-- L2.2: Salary vs department average and company average side by side
SELECT
    name,
    department,
    salary,
    ROUND(AVG(salary) OVER (PARTITION BY department), 0) AS dept_avg,
    ROUND(AVG(salary) OVER (), 0)                        AS company_avg,
    salary - ROUND(AVG(salary) OVER (PARTITION BY department), 0) AS vs_dept
FROM employees
ORDER BY department, salary DESC;

-- L2.3: Who is the top earner in each department? (no subquery, pure window)
SELECT DISTINCT
    department,
    FIRST_VALUE(name)   OVER (PARTITION BY department ORDER BY salary DESC) AS top_earner,
    FIRST_VALUE(salary) OVER (PARTITION BY department ORDER BY salary DESC) AS top_salary
FROM employees;

-- L2.4: Partition by two columns — rank within dept + city
SELECT
    name,
    department,
    city,
    salary,
    RANK() OVER (PARTITION BY department, city ORDER BY salary DESC) AS dept_city_rank
FROM employees
ORDER BY department, city, dept_city_rank;

-- L2.5: NTILE — split each department into salary quartiles
SELECT
    name,
    department,
    salary,
    NTILE(4) OVER (PARTITION BY department ORDER BY salary DESC) AS salary_quartile
FROM employees
ORDER BY department, salary_quartile;


-- ============================================================
--  LEVEL 3 — FRAME CLAUSE
--  ROWS vs RANGE. Running totals. Moving windows.
-- ============================================================

-- L3.1: Running total of sales amount ordered by date (ROWS)
SELECT
    sale_id,
    emp_id,
    sale_date,
    amount,
    SUM(amount) OVER (
        ORDER BY sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total
FROM sales
ORDER BY sale_date;

-- L3.2: Running total per employee (PARTITION + FRAME)
SELECT
    emp_id,
    sale_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY emp_id
        ORDER BY sale_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS emp_running_total
FROM sales
ORDER BY emp_id, sale_date;

-- L3.3: ROWS vs RANGE — see the difference when dates repeat
-- ROWS: physical rows. RANGE: all rows with same ORDER BY value.
SELECT
    order_date,
    amount,
    SUM(amount) OVER (ORDER BY order_date ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_running,
    SUM(amount) OVER (ORDER BY order_date RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_running
FROM orders
ORDER BY order_date;

-- L3.4: Rolling 2-row window (previous row + current row)
SELECT
    emp_id,
    sale_date,
    amount,
    AVG(amount) OVER (
        PARTITION BY emp_id
        ORDER BY sale_date
        ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
    ) AS rolling_2_avg
FROM sales
ORDER BY emp_id, sale_date;


-- ============================================================
--  LEVEL 4 — ROLLING WINDOWS
--  The real stuff. Moving averages, lag/lead, cumulative pct.
-- ============================================================

-- L4.1: 3-sale rolling average per employee
SELECT
    emp_id,
    sale_date,
    amount,
    ROUND(AVG(amount) OVER (
        PARTITION BY emp_id
        ORDER BY sale_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3_avg
FROM sales
ORDER BY emp_id, sale_date;

-- L4.2: LAG and LEAD — compare each sale to previous and next
SELECT
    emp_id,
    sale_date,
    amount,
    LAG(amount, 1)  OVER (PARTITION BY emp_id ORDER BY sale_date) AS prev_sale,
    LEAD(amount, 1) OVER (PARTITION BY emp_id ORDER BY sale_date) AS next_sale,
    amount - LAG(amount, 1) OVER (PARTITION BY emp_id ORDER BY sale_date) AS change_from_prev
FROM sales
ORDER BY emp_id, sale_date;

-- L4.3: Month-over-month order growth (rolling, date-based)
SELECT
    order_date,
    amount,
    SUM(amount) OVER (
        ORDER BY order_date
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ) AS rolling_30day_revenue
FROM orders
ORDER BY order_date;

-- L4.4: Cumulative % contribution of each sale within employee
SELECT
    emp_id,
    sale_date,
    amount,
    SUM(amount) OVER (PARTITION BY emp_id ORDER BY sale_date
                      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative,
    SUM(amount) OVER (PARTITION BY emp_id)                               AS total,
    ROUND(
        SUM(amount) OVER (PARTITION BY emp_id ORDER BY sale_date
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        * 100.0
        / SUM(amount) OVER (PARTITION BY emp_id),
    2) AS cumulative_pct
FROM sales
ORDER BY emp_id, sale_date;

-- L4.5: BOSS QUERY — rolling 3-month avg, rank within region, lag comparison
SELECT
    s.emp_id,
    e.name,
    s.region,
    s.sale_date,
    s.amount,
    ROUND(AVG(s.amount) OVER (
        PARTITION BY s.emp_id
        ORDER BY s.sale_date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3_avg,
    RANK() OVER (
        PARTITION BY s.region
        ORDER BY s.amount DESC
    ) AS rank_in_region,
    LAG(s.amount, 1) OVER (
        PARTITION BY s.emp_id
        ORDER BY s.sale_date
    ) AS prev_amount,
    ROUND(
        (s.amount - LAG(s.amount, 1) OVER (PARTITION BY s.emp_id ORDER BY s.sale_date))
        * 100.0
        / NULLIF(LAG(s.amount, 1) OVER (PARTITION BY s.emp_id ORDER BY s.sale_date), 0),
    2) AS pct_change
FROM sales s
JOIN employees e ON s.emp_id = e.emp_id
ORDER BY s.region, s.sale_date;


-- ============================================================
--  BONUS CHALLENGES — no answers given, figure it out
-- ============================================================

-- CHALLENGE 1:
-- Find employees whose salary is above their department average.
-- Use a window function. No subquery, no CTE.

-- CHALLENGE 2:
-- For each sale, show how many days since the employee's previous sale.
-- Hint: LAG + date arithmetic.

-- CHALLENGE 3:
-- Find the top 2 earners per department. Use DENSE_RANK.
-- Filter using a CTE wrapping the window function.

-- CHALLENGE 4:
-- Calculate a 3-month rolling average of order amounts per category.
-- Show % change of rolling avg vs previous month's rolling avg.

-- CHALLENGE 5 (HARD):
-- For each employee, find their single best sale.
-- Show: that sale amount, their total sales, and what % their best sale was of their total.
-- Do it in one query, no subqueries.


-- ============================================================
--  LEVEL 5 — RANK FUNCTIONS & TOP N ANALYSIS
--  Business problems only. No hints. You decide the function.
-- ============================================================

-- Q1.
-- The CEO wants to give a bonus to the top 3 highest paid employees
-- in each department. Give him a list.
-- (think about what happens when two people have the same salary)

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        name,
        department,
        salary,
        DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dr
    FROM employees
) WHERE dr <= 3;
*/


-- Q2.
-- Sales team wants to know: for each region, who are the top 2
-- salespeople by total revenue? Show their total, not individual sales.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        e.name,
        s.region,
        SUM(s.amount) AS total_revenue,
        RANK() OVER (PARTITION BY s.region ORDER BY SUM(s.amount) DESC) AS rnk
    FROM sales s
    JOIN employees e ON s.emp_id = e.emp_id
    GROUP BY e.name, s.region
)
WHERE rnk <= 2
ORDER BY region, rnk;
*/


-- Q3.
-- Find the single highest sale ever made in each product category.
-- Show the employee name, product, date, and amount.
-- Only one row per product — the absolute best.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        e.name,
        s.product,
        s.sale_date,
        s.amount,
        ROW_NUMBER() OVER (PARTITION BY s.product ORDER BY s.amount DESC) AS rn
    FROM sales s
    JOIN employees e ON s.emp_id = e.emp_id
)
WHERE rn = 1;
*/


-- Q4.
-- HR wants to identify the bottom 2 earners in each city.
-- They need this to benchmark minimum pay. Give them the list.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        name,
        city,
        salary,
        RANK() OVER (PARTITION BY city ORDER BY salary ASC) AS rnk
    FROM employees
)
WHERE rnk <= 2
ORDER BY city, rnk;
*/


-- Q5.
-- For each employee, find which of their sales ranked #1, #2, #3
-- by amount. Show all three ranks. If they have fewer than 3 sales
-- just show what they have.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        e.name,
        s.sale_date,
        s.amount,
        s.product,
        ROW_NUMBER() OVER (PARTITION BY s.emp_id ORDER BY s.amount DESC) AS sale_rank
    FROM sales s
    JOIN employees e ON s.emp_id = e.emp_id
)
WHERE sale_rank <= 3
ORDER BY name, sale_rank;
*/


-- Q6.
-- The company wants to find employees who are in the TOP 25% salary
-- bracket within their department. No hardcoded salary numbers allowed.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        name,
        department,
        salary,
        NTILE(4) OVER (PARTITION BY department ORDER BY salary DESC) AS quartile
    FROM employees
)
WHERE quartile = 1
ORDER BY department, salary DESC;
*/


-- Q7. (HARD)
-- Find customers who placed the highest single order in any given month.
-- So for January show the top customer, February show the top customer, etc.
-- Show: month, customer name, order amount.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT * FROM (
    SELECT
        STRFTIME(order_date, '%Y-%m') AS month,
        customer,
        amount,
        RANK() OVER (
            PARTITION BY STRFTIME(order_date, '%Y-%m')
            ORDER BY amount DESC
        ) AS rnk
    FROM orders
)
WHERE rnk = 1
ORDER BY month;
*/


-- ============================================================
--  LEVEL 6 — DISTRIBUTION ANALYSIS
--  Percentiles, buckets, spread. Business problems only.
--  No hints. You decide the function.
-- ============================================================

-- Q8.
-- Divide all employees into 4 equal salary buckets across the
-- entire company. Label them 1 (highest) to 4 (lowest).
-- Show name, salary, and which bucket they fall in.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT
    name,
    salary,
    NTILE(4) OVER (ORDER BY salary DESC) AS salary_bucket
FROM employees
ORDER BY salary_bucket, salary DESC;
*/


-- Q9.
-- For each sale, show where it falls in the overall distribution
-- of all sales — as a value between 0 and 1.
-- So the lowest sale is 0, the highest is 1, everything else in between.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT
    e.name,
    s.sale_date,
    s.amount,
    ROUND(PERCENT_RANK() OVER (ORDER BY s.amount), 4) AS percent_rank
FROM sales s
JOIN employees e ON s.emp_id = e.emp_id
ORDER BY percent_rank;
*/


-- Q10.
-- Same as above but now do it per region.
-- Where does each sale stand within its own region's distribution?

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT
    e.name,
    s.region,
    s.amount,
    ROUND(PERCENT_RANK() OVER (PARTITION BY s.region ORDER BY s.amount), 4) AS regional_percent_rank,
    ROUND(CUME_DIST()    OVER (PARTITION BY s.region ORDER BY s.amount), 4) AS regional_cume_dist
FROM sales s
JOIN employees e ON s.emp_id = e.emp_id
ORDER BY s.region, regional_percent_rank;
*/


-- Q11.
-- Management wants to know: what salary do you need to earn
-- to be in the top 10% of the company? Top 25%? Top 50%?
-- Give them those three threshold numbers.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT
    PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY salary) AS top_10_pct_threshold,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary) AS top_25_pct_threshold,
    PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY salary) AS median_salary
FROM employees;
*/


-- Q12.
-- For each department, find the median salary.
-- Then show each employee's salary vs their department median.
-- Flag them as 'above median' or 'below median'.

-- YOUR QUERY HERE:




-- ANSWER:
/*
SELECT
    name,
    department,
    salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary)
        OVER (PARTITION BY department) AS dept_median,
    CASE
        WHEN salary > PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary)
                          OVER (PARTITION BY department)
        THEN 'above median'
        ELSE 'below median'
    END AS vs_median
FROM employees
ORDER BY department, salary DESC;
*/


-- Q13.
-- Sales distribution check: for each employee, what % of all
-- company sales (by count) did they make that were below their
-- own average sale amount?
-- Basically: how often do they underperform their own average?

-- YOUR QUERY HERE:




-- ANSWER:
/*
WITH emp_avg AS (
    SELECT
        emp_id,
        AVG(amount) AS avg_amount
    FROM sales
    GROUP BY emp_id
),
ranked AS (
    SELECT
        s.emp_id,
        e.name,
        s.amount,
        ea.avg_amount,
        CUME_DIST() OVER (PARTITION BY s.emp_id ORDER BY s.amount) AS cume_d
    FROM sales s
    JOIN employees e  ON s.emp_id = e.emp_id
    JOIN emp_avg   ea ON s.emp_id = ea.emp_id
)
SELECT DISTINCT
    name,
    ROUND(avg_amount, 2) AS personal_avg,
    ROUND(
        MAX(CASE WHEN amount < avg_amount THEN cume_d ELSE 0 END)
        OVER (PARTITION BY emp_id) * 100,
    1) AS pct_sales_below_personal_avg
FROM ranked
ORDER BY name;
*/


-- Q14. (HARD)
-- Divide each region's sales into 3 equal tiers — high, mid, low.
-- For each tier in each region, show:
--   - how many sales
--   - total revenue
--   - average sale size
-- Give management a clean summary table.

-- YOUR QUERY HERE:




-- ANSWER:
/*
WITH tiered AS (
    SELECT
        region,
        amount,
        NTILE(3) OVER (PARTITION BY region ORDER BY amount DESC) AS tier
    FROM sales
)
SELECT
    region,
    CASE tier WHEN 1 THEN 'High' WHEN 2 THEN 'Mid' ELSE 'Low' END AS tier_label,
    COUNT(*)            AS num_sales,
    ROUND(SUM(amount),  2) AS total_revenue,
    ROUND(AVG(amount),  2) AS avg_sale
FROM tiered
GROUP BY region, tier
ORDER BY region, tier;
*/


-- Q15. (BOSS)
-- Full distribution report per department:
--   - headcount
--   - min, max, median salary
--   - what salary puts you in top 25% of that department
--   - how many employees are above the company-wide median
-- One row per department. No hardcoded numbers.

-- YOUR QUERY HERE:




-- ANSWER:
/*
WITH company_median AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary) AS med
    FROM employees
)
SELECT
    department,
    COUNT(*)                                                                      AS headcount,
    MIN(salary)                                                                   AS min_salary,
    MAX(salary)                                                                   AS max_salary,
    PERCENTILE_CONT(0.5)  WITHIN GROUP (ORDER BY salary)                         AS dept_median,
    PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY salary)                         AS top_25pct_threshold,
    SUM(CASE WHEN salary > (SELECT med FROM company_median) THEN 1 ELSE 0 END)   AS above_company_median
FROM employees
GROUP BY department
ORDER BY department;
*/