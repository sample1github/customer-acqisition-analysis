
-- Customer Acquisition & Segmentation Analysis (SQL)
-- Dataset: 25,000 customer records across 7 countries
-- ============================================================================

use project1

select * from customer_master;

--1.Find customer age above 50
select * from customer_master
where customer_age > 50;

-- find east region customers whose age greater than 40
select * from customer_master
where customer_age > 40 and region = 'East';

-- find all customers east and south region
select * from customer_master
where region = 'East' or region = 'south'
order by region;

-- find all USA,UAE and Canada customers
select * from customer_master
where customer_country in('USA','UAE','Canada')
order by customer_country desc;

--finds the single customer record with the highest Customer Acquisition Cost (CAC) in the table
select top 1 * from customer_master
order by customer_acquisition_cost desc;

-- How do total customer count, cumulative spend, and average CAC compare across regions?
select region,
       COUNT(*) as total_customer,
       ROUND(sum(customer_acquisition_cost),2) as total_cac,
       ROUND(AVG(customer_acquisition_cost),2) as aveg_cac
from customer_master
group by region

--Which customer(s) incurred the highest Customer Acquisition Cost (CAC) in the dataset, 
--including any ties?
SELECT * 
FROM customer_master
WHERE customer_acquisition_cost = (SELECT MAX(customer_acquisition_cost) FROM customer_master);

-- What is the average and total Customer Acquisition Cost and customer count for every combination of country and customer segment?
select customer_country,
       customer_segment,
       COUNT(*) as total_customers,
       ROUND(AVG(customer_acquisition_cost),2) as average_cac,
       ROUND(SUM(customer_acquisition_cost),2) as total_cac
from customer_master
group by customer_country,customer_segment
order by customer_country ASC, average_cac DESC;

-- What percentage of the company's total acquisition spend and total customer base does each segment represent?
SELECT 
    customer_segment,
    COUNT(customer_id) AS total_customers,
    ROUND(COUNT(customer_id) * 100.0 / SUM(COUNT(customer_id)) OVER (), 2) AS customer_share_pct,
    ROUND(SUM(customer_acquisition_cost), 2) AS total_cac_spend,
    ROUND(SUM(customer_acquisition_cost) * 100.0 / SUM(SUM(customer_acquisition_cost)) OVER (), 2) AS spend_share_pct
FROM customer_master
GROUP BY customer_segment
ORDER BY spend_share_pct DESC;

-- How many customers fall into Low (< $30), Medium ($30–$50),
--and High (> $50) acquisition cost tiers across each customer segment?
SELECT 
    customer_segment,
    CASE 
        WHEN customer_acquisition_cost < 30 THEN 'Low CAC (< $30)'
        WHEN customer_acquisition_cost BETWEEN 30 AND 50 THEN 'Medium CAC ($30 - $50)'
        ELSE 'High CAC (> $50)'
    END AS cac_tier,
    COUNT(customer_id) AS customer_count,
    ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac
FROM customer_master
GROUP BY 
    customer_segment,
    CASE 
        WHEN customer_acquisition_cost < 30 THEN 'Low CAC (< $30)'
        WHEN customer_acquisition_cost BETWEEN 30 AND 50 THEN 'Medium CAC ($30 - $50)'
        ELSE 'High CAC (> $50)'
    END
ORDER BY customer_segment, avg_cac ASC;

--Who are the top 3 highest-CAC customers within each customer segment?
with cte as(
select customer_name,
       customer_age,
       customer_country,
       customer_segment,
       RANK() over(partition by customer_segment order by customer_acquisition_cost desc) as rank
from customer_master)
select * from cte
where rank <=3

--find the customer with the highest acquisition cost in each customer segment
with cte as(
select customer_name,
       customer_age,
       customer_country,
       customer_segment,
      ROW_NUMBER() over(partition by customer_segment order by customer_acquisition_cost desc) as rn
from customer_master)
select * from cte
where rn = 1

--find vip male customer in 'USA','UAE'
select * from customer_master
where customer_country in ('USA','UAE')
AND customer_segment = 'VIP'
AND gender = 'Male'
order by customer_country;

--Are there any gender-based differences in acquisition volume or cost spread 
--(minimum, maximum, and average CAC) within our VIP customer tier?"
select gender,customer_segment,
       COUNT(*) as total_numbers,
       ROUND(SUM(customer_acquisition_cost),2) as total_cac,
       AVG(customer_acquisition_cost) as avg_cac,
       ROUND(MAX(customer_acquisition_cost),2) as highest_cost,
       ROUND(MIN(customer_acquisition_cost),2) as lowest_cost
from customer_master
WHERE customer_segment = 'VIP'
group by gender,customer_segment

-- DATA INTEGRITY & HYGIENE CHECK
-- Verify total rows, unique customer IDs, and missing values
SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(CASE WHEN customer_acquisition_cost IS NULL THEN 1 ELSE 0 END) AS missing_cac,
    SUM(CASE WHEN customer_segment IS NULL THEN 1 ELSE 0 END) AS missing_segment
FROM customer_master;


--OVERALL SUMMARY METRICS
SELECT 
    ROUND(AVG(customer_age), 2) AS avg_customer_age,
    ROUND(AVG(customer_acquisition_cost), 2) AS overall_avg_cac,
    ROUND(MIN(customer_acquisition_cost), 2) AS min_cac,
    ROUND(MAX(customer_acquisition_cost), 2) AS max_cac,
    ROUND(SUM(customer_acquisition_cost), 2) AS total_acquisition_spend
FROM customer_master;


-- CUSTOMER SEGMENT PERFORMANCE (Volume vs. Average CAC)
SELECT 
    customer_segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2) AS customer_share_pct,
    ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac,
    ROUND(SUM(customer_acquisition_cost), 2) AS total_cac_spend
FROM customer_master
GROUP BY customer_segment
ORDER BY avg_cac DESC;


--REGIONAL PERFORMANCE BY COUNTRY
SELECT 
    customer_country,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(customer_age), 1) AS avg_age,
    ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac,
    ROUND(SUM(customer_acquisition_cost), 2) AS total_cac_spend
FROM customer_master
GROUP BY customer_country
ORDER BY total_customers DESC;


-- COUNTRY × SEGMENT CAC BREAKDOWN (Matches Python Heatmap)
SELECT 
    customer_country,
    customer_segment,
    COUNT(customer_id) AS customer_count,
    ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac
FROM customer_master
GROUP BY customer_country, customer_segment
ORDER BY customer_country, avg_cac DESC;


-- AGE BRACKET SEGMENTATION (Using CASE WHEN)
SELECT 
    CASE 
        WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
        WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
        WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
        ELSE '51+'
    END AS age_group,
    customer_segment,
    COUNT(customer_id) AS total_customers,
    ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac
FROM customer_master
GROUP BY 
    CASE 
        WHEN customer_age BETWEEN 18 AND 25 THEN '18-25'
        WHEN customer_age BETWEEN 26 AND 35 THEN '26-35'
        WHEN customer_age BETWEEN 36 AND 50 THEN '36-50'
        ELSE '51+'
    END,
    customer_segment
ORDER BY age_group, total_customers DESC;


--HIGH-COST SEGMENTS ABOVE OVERALL AVERAGE CAC (Using CTE)
WITH overall_benchmark AS (
    SELECT AVG(customer_acquisition_cost) AS benchmark_cac
    FROM customer_master
)
SELECT 
    c.customer_country,
    c.customer_segment,
    ROUND(AVG(c.customer_acquisition_cost), 2) AS segment_avg_cac,
    ROUND(o.benchmark_cac, 2) AS overall_avg_cac
FROM customer_master c
CROSS JOIN overall_benchmark o
GROUP BY c.customer_country, c.customer_segment, o.benchmark_cac
HAVING AVG(c.customer_acquisition_cost) > o.benchmark_cac
ORDER BY segment_avg_cac DESC;

---- Which country has the lowest average CAC (most cost-efficient acquisition) for each segment?
WITH segment_country_cac AS (
    SELECT 
        customer_segment,
        customer_country,
        COUNT(customer_id) AS total_customers,
        ROUND(AVG(customer_acquisition_cost), 2) AS avg_cac,
        DENSE_RANK() OVER (
            PARTITION BY customer_segment 
            ORDER BY AVG(customer_acquisition_cost) ASC
        ) AS efficiency_rank
    FROM customer_master
    GROUP BY customer_segment, customer_country
)
SELECT 
    customer_segment,
    customer_country,
    total_customers,
    avg_cac
FROM segment_country_cac
WHERE efficiency_rank = 1
ORDER BY avg_cac ASC;