--1. Loading Data

--Creating table
CREATE TABLE retail_sales (
    transaction_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    category VARCHAR(100),
    item VARCHAR(255),               
    price_per_unit NUMERIC(10, 2),   
    quantity NUMERIC(10, 2),         
    total_spent NUMERIC(10, 2),
    payment_method VARCHAR(50),
    location VARCHAR(50),
    transaction_date TIMESTAMP,      
    discount_applied BOOLEAN         
);


--Copying from CSV for our table
COPY retail_sales(
    transaction_id, customer_id, category, item, 
    price_per_unit, quantity, total_spent, 
    payment_method, location, transaction_date, discount_applied
)
FROM 'retail_store_sales.csv' 
WITH (FORMAT CSV, HEADER True, DELIMITER ',');


--2. Data Cleaning

SELECT * FROM retail_sales


-- Check and count null values
SELECT
	COUNT(*) FILTER (WHERE transaction_id IS NULL) AS missing_transaction,
	COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer,
	COUNT(*) FILTER (WHERE category IS NULL) AS missing_category,
	COUNT(*) FILTER (WHERE item IS NULL) AS missing_item,
    COUNT(*) FILTER (WHERE price_per_unit IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
    COUNT(*) FILTER (WHERE total_spent IS NULL) AS missing_total,
	COUNT(*) FILTER (WHERE payment_method IS NULL) AS missing_payment,
	COUNT(*) FILTER (WHERE location IS NULL) AS missing_location,
	COUNT(*) FILTER (WHERE transaction_date IS NULL) AS missing_date,
    COUNT(*) FILTER (WHERE discount_applied IS NULL) AS missing_discount
FROM retail_sales;

SELECT *
FROM retail_sales
WHERE price_per_unit IS NULL;


--price_per_unit missing, but quantity and total exist, so we can calculate missing price_per_unit
UPDATE retail_sales
SET price_per_unit = total_spent / quantity
WHERE price_per_unit IS NULL AND quantity > 0;


--Now let's check if calculated correctly
SELECT 
    transaction_id, 
    price_per_unit, 
    quantity, 
    total_spent,
    (total_spent / quantity) AS expected_price
FROM retail_sales
WHERE price_per_unit != (total_spent / quantity);


--Checking if we can calculate missing quantity and total_spent the same way as price_per_unit
SELECT *
FROM retail_sales
WHERE quantity IS NULL AND price_per_unit IS NOT NULL AND total_spent IS NOT NULL;

SELECT *
FROM retail_sales
WHERE total_spent IS NULL AND price_per_unit IS NOT NULL AND quantity IS NOT NULL;


--Since we can't calculate total_spent and quantity, let's check mean and median so we can fill null values
SELECT 
   ROUND(AVG(total_spent), 2) AS mean_spent,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY total_spent) AS median_spent
FROM retail_sales;

--We can see that the data is right-skewed with a mean (129.65) being significantly higher than the median (108.5)


SELECT 
    ROUND(AVG(quantity), 2) AS mean_quantity,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY quantity) AS median_quantity
FROM retail_sales;

--Mean and median almost the same. It is better to fill quantity first and then calculate total_spent
--The mean is a decimal, so it doesn't make sense for a transaction. Let's use median to fill null values 

UPDATE retail_sales
SET quantity = (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY quantity) AS median_quantity FROM retail_sales)
WHERE quantity IS NULL;


--Now we can calculate and fill missing values in total_spent
UPDATE retail_sales
SET total_spent = price_per_unit * quantity
WHERE total_spent IS NULL;


--Now let's check if total spent calculated correctly
SELECT 
    transaction_id, 
    price_per_unit, 
    quantity, 
    total_spent,
    (price_per_unit * quantity) AS expected_total
FROM retail_sales
WHERE total_spent != (price_per_unit * quantity);


--We're gonna fill null values in item column with 'Unknown'
UPDATE retail_sales
SET item = 'Unknown'
WHERE item IS NULL;


--If discount_applied is null, so it probably means that discount wasn't applied, so just fill nulls with False
UPDATE retail_sales
SET discount_applied = FALSE
WHERE discount_applied IS NULL;


--Checking if there are negative or 0 values
SELECT
	MIN(price_per_unit) as min_price,
	MIN(quantity) as min_quantity,
	MIN(total_spent) as min_total
FROM retail_sales;


--Checking outliers
WITH Quartiles AS (
    SELECT 
        percentile_cont(0.25) WITHIN GROUP (ORDER BY total_spent) AS q1,
        percentile_cont(0.75) WITHIN GROUP (ORDER BY total_spent) AS q3
    FROM retail_sales
),
Bounds AS (
    SELECT 
        q1, q3,
        (q3 - q1) AS iqr,
        (q1 - 1.5 * (q3 - q1)) AS lower_b,
        (q3 + 1.5 * (q3 - q1)) AS upper_b
    FROM Quartiles
)
SELECT * FROM retail_sales, Bounds
WHERE total_spent < lower_b OR total_spent > upper_b;

--It seems like there are no errors and we got outliers because of high prices of some products, so we should keep them


--EDA

--Which Category is the top performer by revenue?
SELECT
	category,
	SUM(total_spent) as total_revenue,
	COUNT(transaction_id) as count_transaction,
	AVG(total_spent) as avg_transaction_value
FROM retail_sales
GROUP BY category
ORDER BY total_revenue DESC;

--"Furniture" and "Electric household essentials" are the highest revenue drivers.
--While high-frequency items like "Milk Products" have more transactions,
--"Furniture" drives higher total revenue due to its higher price per unit.


--Does a Discount actually increase the Quantity sold?
SELECT
	discount_applied,
	COUNT(discount_applied)
FROM retail_sales
GROUP BY discount_applied


SELECT 
	discount_applied,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY quantity) AS median_quantity
FROM retail_sales
GROUP BY discount_applied;

--The Median Quantity remains stable at regardless of whether a discount was applied.


--Does Location affect Spending (Online vs. In-store)?
SELECT 
	location,
	percentile_cont(0.5) WITHIN GROUP (ORDER BY total_spent) AS median_total
FROM retail_sales
GROUP BY location;

--The median spending in both locations is nearly identical


--What is the most popular Payment Method?
SELECT 
    payment_method,
    COUNT(*) as total_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 1) as percentage
FROM retail_sales
GROUP BY payment_method
ORDER BY percentage DESC;

--The market share is split relatively evenly among Cash, Credit Card, and Digital Wallet.
--No single method holds a monopoly, though Cash is the most preferred at 34.3%


--What is the Sales Trend over time?
WITH MonthlySales AS (
    SELECT 
        DATE_TRUNC('month', transaction_date) AS sales_month,
        SUM(total_spent) AS current_month_revenue
    FROM retail_sales
    GROUP BY 1
)
SELECT 
    sales_month,
    current_month_revenue,
    LAG(current_month_revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
    ROUND(((current_month_revenue - LAG(current_month_revenue) OVER (ORDER BY sales_month)) 
           / LAG(current_month_revenue) OVER (ORDER BY sales_month) * 100), 2) AS pct_growth
FROM MonthlySales;

--The revenue trend is relatively stable with mild seasonal fluctuations and recurring peaks at the beginning of each year.