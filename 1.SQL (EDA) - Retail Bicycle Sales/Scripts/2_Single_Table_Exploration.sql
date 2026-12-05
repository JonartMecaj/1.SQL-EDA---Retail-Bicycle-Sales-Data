-- Find the youngest customer/s
select 
	customer_id,
	first_name,
	last_name,
	birthdate,
	DATEDIFF(YEAR,birthdate,last_order_date) - case when DATEADD(YEAR,DATEDIFF(YEAR,birthdate,last_order_date),birthdate) > last_order_date then 1 else 0 end Years_Old
from(
select 
	*,
	max(birthdate) over() AS max_birthdate,
	(select max(order_date) from gold.fact_sales_cleaned) AS last_order_date
from gold.dim_customers_cleaned)t1
where birthdate = max_birthdate

--Find all distinct countries
select distinct country
from gold.dim_customers_cleaned

-------------------------------------------------------------------------------------------------------------

--Find all distinc product categories
select distinct category
from gold.dim_products_cleaned

--Make further categorie exploration
select	distinct category,subcategory
from gold.dim_products_cleaned

-------------------------------------------------------------------------------------------------------------

--Find earliest order date, latest order date and how many years/month of sales history is registered
select 
	Earliest_Order_Date,
	Latest_Order_Date,
	DATEDIFF(MONTH,Earliest_Order_Date,Latest_Order_Date) + 1 Months_Of_History
from(
	select 
		max(order_date) Latest_Order_Date,
		min(order_date) Earliest_Order_Date
	from gold.fact_sales_cleaned)t1

-------------------------------------------------------------------------------------------------------------

--Find total cost of products
select 
	sum(cost)Total_Cost_Of_Products
from gold.dim_products_cleaned

-- Find total number of orders
select COUNT(distinct order_number)Total_Orders
from gold.fact_sales_cleaned

--Find total quantity sold
select 
	sum(quantity) Total_Quantity_Sold
from gold.fact_sales_cleaned

--Find total sales amount
select 
	SUM(sales_amount) Total_Sales_Amount
from gold.fact_sales_cleaned

--Find average selling price
select 
	avg(sales_amount) Average_Selling_Price
from gold.fact_sales_cleaned

--Find total number of products
select 
	COUNT(product_key)Total_Number_Of_Products
from gold.dim_products_cleaned

--Find total number of customers
select 
	COUNT(customer_key)Total_Number_Of_Customers
from gold.dim_customers_cleaned

---------------------------------------------------------------------------------------------------------------------------------------

--Generate a report with all the totals information founded
select 'Total_Cost_Of_Products' AS Metrics_Name,sum(cost) AS Metrics_Number from gold.dim_products_cleaned
UNION ALL
select 'Total_Orders', COUNT(distinct order_number)from gold.fact_sales_cleaned
UNION ALL
select 'Total_Quantity_Sold', sum(quantity) from gold.fact_sales_cleaned
UNION ALL
select 'Total_Sales_Amount', SUM(sales_amount) from gold.fact_sales_cleaned
UNION ALL
select 'Average_Selling_Price', avg(sales_amount) from gold.fact_sales_cleaned
UNION ALL
select 'Total_Number_Of_Products', COUNT(product_key) from gold.dim_products_cleaned
UNION ALL
select 'Total_Number_Of_Customers', COUNT(customer_key) from gold.dim_customers_cleaned