# Retail Sales Analysis SQL Project

## Project Overview

**Project Title**: Retail Sales Analysis 
**Database**: `p1_retail_db`

## Objectives

1. **Set up a retail sales database**: Create and populate a retail sales database with the provided sales data.
2. **Data Cleaning**: Identify and remove any records with missing or null values.
3. **Exploratory Data Analysis (EDA)**: Perform basic exploratory data analysis to understand the dataset.
4. **Business Analysis**: Use SQL to answer specific business questions and derive insights from the sales data.

## Project Structure

### 1. Database Setup

- **Database Creation**: The project starts by creating a database named `sql_project`.
- **Table Creation**: A table named `retail_Data` is created to store the sales data. The table structure includes columns for transaction ID, sale date, sale time, customer ID, gender, age, product category, quantity sold, price per unit, cost of goods sold (COGS), and total sale amount.

```sql
CREATE DATABASE sql_project;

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
```

### 2. Data Cleaning & Exploration

- **Data Cleaning**: Checking and deleting null rows which not required.
- **Checking**: Checking which columns have null
```sql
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
```
-**Cleaning**: deleting only the rows where quantity, price_per_unit, cogs and total_sale all these columns are empty as it is of no use and replacing columns where age column is just empty with 0.
```sql
DELETE FROM Retail_Data WHERE quantiy IS NULL AND price_per_unit IS NULL AND cogs IS NULL AND total_sale IS NULL;
UPDATE Retail_Data SET age = 0 WHERE age IS NULL;
```


- **Distinct Customer Count**: How many distinct customers we have in whole period.
- **Sales Count**: how many sales record done
- **Category Count**: How many unique category present in retail store
- **Category Name**: Distinct category names in reatil store

```sql
SELECT COUNT(DISTINCT customer_id) AS unique_customer_count FROM Retail_Data;
SELECT COUNT(customer_id) AS sales_count FROM Retail_Data;
SELECT COUNT(DISTINCT category) AS unique_category_count FROM Retail_Data;
SELECT DISTINCT category FROM retail_sales;
SELECT DISTINCT category AS unique_category_name FROM Retail_Data;
```

### 3. Data Analysis & Findings

The following SQL queries were developed to answer specific business questions:

1. **Write a SQL Query to retrieve all columns for sales made on '2022-11-05' to ''2022-12-05'**:
```sql
SELECT 
    *
FROM
    Retail_Data
WHERE
    sale_date BETWEEN '20222-11-05' AND '2022-12-05';
```

2. **Write a SQL Query to retrieve all transactions where category is Clothing or Beauty and and quantity sold is more than or equal to 4 in the month of Nov-2022**:
```sql
SELECT 
    *
FROM
    Retail_Data
WHERE
    category IN ('Clothing' , 'Beauty')
        AND quantity >= 4
        AND MONTH(sale_date) = 11
        AND YEAR(sale_date) = 2022;
```

3. **Write a SQL Query to calculate the total sales for each category**:
```sql
SELECT 
    category, SUM(total_sale) AS Total_Sale
FROM
    Retail_Data
GROUP BY category;
```

4. **Write a SQL Query to find the average age of customers who purchased from the 'beauty' category**:
```sql
SELECT 
    ROUND(AVG(age), 2) AS average_age
FROM
    Retail_Data
WHERE
    category = 'Beauty';
```

5. **Write a SQL Query to find all transactions where the total sale is greater than 1000**:
```sql
SELECT 
    *
FROM
    Retail_Data
WHERE
    total_sale > 1000;
```

6. **Write a SQL Query to find the total no of transactions made by each gender in each category**:
```sql
SELECT 
    gender,
    category,
    COUNT(transactions_id) AS transaction_count
FROM
    Retail_Data
GROUP BY gender , category
ORDER BY gender;
```

7. **Write a SQL Query to calculate the highest average sell amount and month each year**:
```sql
with cte AS(
SELECT YEAR(sale_date) AS _Year_, MONTH(sale_date) AS _Month_, ROUND(AVG(total_sale),2) AS Net_Avg 
FROM Retail_Data GROUP BY YEAR(sale_date), MONTH(sale_date)),
cte2 AS
(SELECT *, RANK() OVER (PARTITION BY _Year_ ORDER BY Net_Avg DESC) AS rnk FROM cte)
SELECT _Year_, _Month_, Net_Avg FROM cte2 WHERE rnk = 1;
```

8. **Write a SQL Query to find the TOP 5 customers based on the highest total sales**:
```sql
SELECT 
    customer_id, SUM(total_sale) AS Net_Price
FROM
    Retail_Data
GROUP BY customer_id
ORDER BY SUM(total_sale) DESC
LIMIT 5;
```

9. **Write a SQL Query to find the number of unique customers who purchased items from each category**:
```sql
SELECT 
    category,
    COUNT(DISTINCT customer_id) AS distinct_Customer_count
FROM
    Retail_Data
GROUP BY category;
```

10. **Write a SQL Query to create Shift and Number of Orders (Example Morning <=12, Afternoon Between 12 & 17, Evening > 17)**:
```sql
with hourly_shift AS (
SELECT *, CASE WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
WHEN EXTRACT(HOUR FROM sale_time) >= 12 AND EXTRACT(HOUR FROM sale_time) <= 17 THEN 'Afternoon'
WHEN EXTRACT(HOUR FROM sale_time) > 17 THEN 'Evening' END AS Shift FROM Retail_Data)
SELECT Shift, COUNT(transactions_id) AS cnt FROM hourly_shift GROUP BY Shift;
```

## Findings

- **Customer Demographics**: The dataset includes customers from various age groups, with sales distributed across different categories such as Clothing and Beauty.
- **High-Value Transactions**: Several transactions had a total sale amount greater than 1000, indicating premium purchases.
- **Sales Trends**: Monthly analysis shows variations in sales, helping identify peak seasons.
- **Customer Insights**: The analysis identifies the top-spending customers and the most popular product categories.

## Reports

- **Sales Summary**: A detailed report summarizing total sales, customer demographics, and category performance.
- **Trend Analysis**: Insights into sales trends across different months and shifts.
- **Customer Insights**: Reports on top customers and unique customer counts per category.


## Author - Sandeep Bhattacharya

This project is part of my portfolio, showcasing the SQL skills essential for data analyst roles.
