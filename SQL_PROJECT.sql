-- SQL Retail Sales Analysis - Project
CREATE DATABASE sql_project;
USE sql_project;

-- Drop Similar Name Table
DROP TABLE IF EXISTS Retail_Data;

-- Table Creation
CREATE TABLE Retail_Data 
(
	transactions_id	int ,
	sale_date DATE,
	sale_time TIME,
	customer_id	INT,
	gender VARCHAR(15),
	age	INT,
    category VARCHAR(20),
	quantiy	INT,
	price_per_unit FLOAT,
	cogs FLOAT,
	total_sale FLOAT
);

-- Renaming the quantiy column to quantity
ALTER TABLE Retail_Data RENAME COLUMN quantiy TO quantity;

-- Data insertion
-- used import wizard

-- viewing how many rows present to check all data inserted
SELECT COUNT(*) FROM Retail_Data;
-- noticed 1987 rows entered in Retail_Data but in EXCEL 2000 rows are there

-- for checking what rows are not entering the table created a temporary table naming retail_sales_check and applied a left join logic for checking
SELECT staging.*
FROM retail_sales_check AS staging
LEFT JOIN retail_data AS final 
  ON staging.transactions_id = final.transactions_id
WHERE final.transactions_id IS NULL;
-- identified what rows not entered

-- inserting all data into original table by creating all columns text and then transforming them to the required datatype
DROP TABLE IF EXISTS Retail_Data;
CREATE TABLE Retail_Data (
    transactions_id INT,
    sale_date TEXT,     -- Changed to TEXT to accept "NA" or formatting issues
    sale_time TEXT,     -- Changed to TEXT
    customer_id INT,
    gender VARCHAR(15),
    age TEXT,           -- Changed to TEXT to accept "NA"
    category VARCHAR(20),
    quantity TEXT,        -- Changed to TEXT to accept "NA"
    price_per_unit TEXT, -- Changed to TEXT to accept "NA"
    cogs TEXT,           -- Changed to TEXT to accept "NA"
    total_sale TEXT      -- Changed to TEXT to accept "NA"
);
-- 1. Convert "NA" or empty strings to NULL across all columns
UPDATE Retail_Data SET 
    age = IF(age = 'NA' OR age = '', NULL, age),
    quantiy = IF(quantiy = 'NA' OR quantiy = '', NULL, quantiy),
    price_per_unit = IF(price_per_unit = 'NA' OR price_per_unit = '', NULL, price_per_unit),
    cogs = IF(cogs = 'NA' OR cogs = '', NULL, cogs),
    total_sale = IF(total_sale = 'NA' OR total_sale = '', NULL, total_sale);

-- 2. Modify the columns back to their original numeric types
ALTER TABLE Retail_Data 
    MODIFY age INT,
    MODIFY quantity INT,
    MODIFY price_per_unit FLOAT,
    MODIFY cogs FLOAT,
    MODIFY total_sale FLOAT,
    MODIFY sale_date DATE,
    MODIFY sale_time TIME;

-- checking whether all data entered now
SELECT COUNT(*) FROM Retail_Data;

-- Data Cleaning
-- checking and deleting null rows which not required
SELECT 
    *
FROM
    Retail_Data
WHERE
    transactions_id IS NULL
        OR sale_date IS NULL
        OR sale_time IS NULL
        OR customer_id IS NULL
        OR gender IS NULL
        OR age IS NULL
        OR category IS NULL
        OR quantity IS NULL
        OR price_per_unit IS NULL
        OR cogs IS NULL
        OR total_sale IS NULL;

/*deleting only the rows where quantity, price_per_unit, cogs and total_sale all these columns are empty as it is of no use 
and replacing columns where age column is just empty with 0*/
DELETE FROM Retail_Data WHERE quantiy IS NULL AND price_per_unit IS NULL AND cogs IS NULL AND total_sale IS NULL;
UPDATE Retail_Data SET age = 0 WHERE age IS NULL;

-- DATA EXPLORATION

-- how many distinct customers we have in whole period
SELECT COUNT(DISTINCT customer_id) AS unique_customer_count FROM Retail_Data;

-- how many sales record done
SELECT COUNT(customer_id) AS sales_count FROM Retail_Data;

-- How many unique category present in retail store
SELECT COUNT(DISTINCT category) AS unique_category_count FROM Retail_Data;

-- distinct category names in reatil store
SELECT DISTINCT category AS unique_category_name FROM Retail_Data;

-- Data Analysis & Business Key problems and answers

-- Q1. Write a SQL Query to retrieve all columns for sales made on '2022-11-05' to ''2022-12-05'
SELECT 
    *
FROM
    Retail_Data
WHERE
    sale_date BETWEEN '20222-11-05' AND '2022-12-05';

-- Q2. Write a SQL Query to retrieve all transactions where category is Clothing or Beauty and and quantity sold is more than or equal to 4 in the month of Nov-2022
SELECT 
    *
FROM
    Retail_Data
WHERE
    category IN ('Clothing' , 'Beauty')
        AND quantity >= 4
        AND MONTH(sale_date) = 11
        AND YEAR(sale_date) = 2022;

-- Q3. Write a SQL Query to calculate the total sales for each category
SELECT 
    category, SUM(total_sale) AS Total_Sale
FROM
    Retail_Data
GROUP BY category;

-- Q4. Write a SQL Query to find the average age of customers who purchased from the 'beauty' category
SELECT 
    ROUND(AVG(age), 2) AS average_age
FROM
    Retail_Data
WHERE
    category = 'Beauty';

-- Q5. Write a SQL Query to find all transactions where the total sale is greater than 1000
SELECT 
    *
FROM
    Retail_Data
WHERE
    total_sale > 1000;

-- Q6. Write a SQL Query to find the total no of transactions made by each gender in each category
SELECT 
    gender,
    category,
    COUNT(transactions_id) AS transaction_count
FROM
    Retail_Data
GROUP BY gender , category
ORDER BY gender;

-- Q7. Write a SQL Query to calculate the highest average sell amount and month each year
with cte AS(
SELECT YEAR(sale_date) AS _Year_, MONTH(sale_date) AS _Month_, ROUND(AVG(total_sale),2) AS Net_Avg 
FROM Retail_Data GROUP BY YEAR(sale_date), MONTH(sale_date)),
cte2 AS
(SELECT *, RANK() OVER (PARTITION BY _Year_ ORDER BY Net_Avg DESC) AS rnk FROM cte)
SELECT _Year_, _Month_, Net_Avg FROM cte2 WHERE rnk = 1;

-- Q8 Write a SQL Query to find the TOP 5 customers based on the highest total sales
SELECT 
    customer_id, SUM(total_sale) AS Net_Price
FROM
    Retail_Data
GROUP BY customer_id
ORDER BY SUM(total_sale) DESC
LIMIT 5;

-- Q9 Write a SQL Query to find the number of unique customers who purchased items from each category
SELECT 
    category,
    COUNT(DISTINCT customer_id) AS distinct_Customer_count
FROM
    Retail_Data
GROUP BY category;

-- Q10 Write a SQL Query to create Shift and Number of Orders (Example Morning <=12, Afternoon Between 12 & 17, Evening > 17)
with hourly_shift AS (
SELECT *, CASE WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
WHEN EXTRACT(HOUR FROM sale_time) >= 12 AND EXTRACT(HOUR FROM sale_time) <= 17 THEN 'Afternoon'
WHEN EXTRACT(HOUR FROM sale_time) > 17 THEN 'Evening' END AS Shift FROM Retail_Data)
SELECT Shift, COUNT(transactions_id) AS cnt FROM hourly_shift GROUP BY Shift;

-- end of project