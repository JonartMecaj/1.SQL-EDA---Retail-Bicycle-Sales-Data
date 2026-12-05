
--Use Project's Database
use DataWarehouseAnalytics;

-------------------------------------------------------------------------------------------------------------------------------------------------

--Check Table schemas
select *
from INFORMATION_SCHEMA.COLUMNS;

select *
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'dim_customers';

select *
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'dim_products';

select *
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'fact_sales';

-------------------------------------------------------------------------------------------------------------------------------------------------

--Verify Row Counts
select 'gold.dim_customers' AS Table_Name,count(*) as Row_count from gold.dim_customers
UNION ALL
select 'gold.dim_products',count(*) from gold.dim_products
UNION ALL
select 'gold.fact_sales',count(*) from gold.fact_sales

-------------------------------------------------------------------------------------------------------------------------------------------------

--Duplicate Check (Customers Table)
select 
	customer_key,
	Rank
from(
select customer_key,
	row_number() over(partition by customer_key order by customer_id )Rank
from gold.dim_customers)t1
where Rank > 1;

--Duplicate Check (Products Table)
select 
	product_key,
	Rank
from(
select 
	product_key,
	ROW_NUMBER()over(partition by product_key order by product_id)Rank
from gold.dim_products)t1
where Rank > 1;

--Duplicate Check (Sales Table)
select 
	order_number,
	product_key,
	Rank
from(
select 
	order_number,
	product_key,
	ROW_NUMBER() over(partition by order_number,product_key order by order_number,product_key)Rank
from gold.fact_sales)t1
where Rank > 1;

-------------------------------------------------------------------------------------------------------------------------------------------------

--NULL Check (Customers Table)
select 'customer_key' AS Column_Name, COUNT(*) AS NULLs_Count from gold.dim_customers where customer_key is null 
UNION ALL
select 'customer_id' , COUNT(*) from gold.dim_customers where customer_id is null 
UNION ALL
select 'customer_number', COUNT(*) from gold.dim_customers where customer_number is null or TRIM(customer_number) = ''
UNION ALL
select 'first_name', COUNT(*) from gold.dim_customers where first_name is null or TRIM(first_name) = ''
UNION ALL
select 'last_name', COUNT(*) from gold.dim_customers where last_name is null or TRIM(last_name) = ''
UNION ALL
select 'country', COUNT(*) from gold.dim_customers where country is null or TRIM(country) in ('','n/a')
UNION ALL
select 'martial_status', COUNT(*) from gold.dim_customers where marital_status is null or TRIM(marital_status) = ''
UNION ALL
select 'gender', COUNT(*) from gold.dim_customers where gender is null or TRIM(gender) in ('','n/a')
UNION ALL
select 'birthdate',COUNT(*) from gold.dim_customers where birthdate is null 
UNION ALL
select 'create_date', COUNT(*) from gold.dim_customers where create_date is null;

-------------------------------------------------------------------------------------------------------------------------------------------------

-- NULL Check (Products Table)
select 'product_key' AS Column_Name,COUNT(*) AS NULLs_Count from gold.dim_products where product_key is null
UNION ALL
select 'product_id' AS Column_Name,COUNT(*) AS NULLs_Count from gold.dim_products where product_id is null
UNION ALL
select 'product_number', COUNT(*) from gold.dim_products where product_number is null or TRIM(product_number) = ''
UNION ALL
select 'product_name', COUNT(*) from gold.dim_products where product_name is null or TRIM(product_name) = ''
UNION ALL
select 'category_id', COUNT(*) from gold.dim_products where category_id is null or TRIM(category_id) = ''
UNION ALL
select 'category', COUNT(*) from gold.dim_products where category is null or TRIM(category) = ''
UNION ALL
select 'subcategory', COUNT(*) from gold.dim_products where subcategory is null or TRIM(subcategory) = ''
UNION ALL
select 'maintenance', COUNT(*) from gold.dim_products where maintenance is null or TRIM(maintenance) = ''
UNION ALL
select 'cost', COUNT(*) from gold.dim_products where cost is null
UNION ALL
select 'product_line', COUNT(*) from gold.dim_products where product_line is null or TRIM(product_line) in ('','n/a')
UNION ALL
select 'start_date', COUNT(*) from gold.dim_products where start_date is null;

-------------------------------------------------------------------------------------------------------------------------------------------------

--NULL Check (Sales Table)


select 'order_number' AS Column_Name, COUNT(*) AS NULLs_Count from gold.fact_sales where order_number is null or TRIM(order_number) = ''
UNION ALL
select 'product_key', COUNT(*) from gold.fact_sales where product_key is null
UNION ALL
select 'customer_key', COUNT(*) from gold.fact_sales where customer_key is null
UNION ALL 
select 'order_date', COUNT(*) from gold.fact_sales where order_date is null
UNION ALL
select 'shipping_date', COUNT(*) from gold.fact_sales where shipping_date is null
UNION ALL
select 'due_date', COUNT(*) from gold.fact_sales where due_date is null
UNION ALL
select 'sales_amount', COUNT(*) from gold.fact_sales where sales_amount is null
UNION ALL
select 'quantity', COUNT(*) from gold.fact_sales where quantity is null
UNION ALL
select 'price', COUNT(*) from gold.fact_sales where price is null;

------------------------------------------------------------------------------------------------------------------------------------------------

--Find rows with bad values

select *
from gold.fact_sales
where quantity < 0 or sales_amount < 0 or price < 0 or order_date > shipping_date

select *
from gold.dim_products
where cost < 0

------------------------------------------------------------------------------------------------------------------------------------------------

--Foreign-Key Check

select
    fs.*
from gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS dc
    on fs.customer_key = dc.customer_key
where fs.customer_key IS NOT NULL
AND dc.customer_key IS NULL;

select
    fs.*
from gold.fact_sales AS fs
LEFT JOIN gold.dim_products AS dp
    on fs.product_key = dp.product_key
where fs.product_key IS NOT NULL
AND dp.product_key IS NULL;

------------------------------------------------------------------------------------------------------------------------------------------------

--Creating Clean views for further analysis
GO
CREATE view gold.dim_customers_cleaned AS
(
	select 
		customer_key,
		customer_id,
		TRIM(customer_number) AS customer_number,
		TRIM(first_name) AS first_name,
		TRIM(last_name) AS last_name,
		case
		when country = 'n/a' OR country is null or TRIM(country) = '' then 'Unknown'
		else TRIM(country)
		end as country,
		TRIM(marital_status) as marital_status,
		case
		when gender = 'n/a' or gender is null or TRIM(gender) = '' then 'Unknown'
		else TRIM(gender)
		end AS gender,
		birthdate,
		create_date
	from gold.dim_customers
)
GO
CREATE VIEW gold.dim_products_cleaned AS 
(
	select 
		product_key,
		product_id,
		TRIM(product_number) AS product_number,
		TRIM(product_name) AS product_name,
		TRIM(category_id) AS category_id,
		TRIM(category) AS category,
		TRIM(subcategory) AS subcategory,
		TRIM(maintenance) AS maintenance,
		cost,
		case
		when product_line = 'n/a' or product_line is null or TRIM(product_line) = '' then 'Unknown'
		else TRIM(product_line)
		end AS product_line,
		start_date
	from gold.dim_products
)
GO
CREATE VIEW gold.fact_sales_cleaned AS 
(
	select 
		TRIM(order_number) AS order_number,
		product_key,
		customer_key,
		order_date,
		shipping_date,
		due_date,
		sales_amount,
		quantity,
		price
	from gold.fact_sales
)
GO