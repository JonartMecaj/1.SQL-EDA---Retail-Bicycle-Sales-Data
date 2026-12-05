--Find total revenue by country
select 
	c.Country,
	SUM(s.sales_amount)Total_Sales
from gold.fact_sales_cleaned as s
left join gold.dim_customers_cleaned as c
on s.customer_key = c.customer_key
group by c.country
order by Total_Sales desc

--Find total revenue by category
select 
	p.category,
	isnull(SUM(s.sales_amount),0)Total_Sales
from gold.dim_products_cleaned as p
left join gold.fact_sales_cleaned as s
on s.product_key = p.product_key
where p.category is not null
group by p.category
order by Total_Sales Desc

--Find 10 best performing product
select top 10
	s.product_key,
	p.product_name,
	p.category,
	p.subcategory,
	SUM(s.sales_amount)Total_Revenue
from gold.fact_sales_cleaned as s
left join gold.dim_products_cleaned as p
on s.product_key = p.product_key
group by s.product_key, p.product_name, p.category, p.subcategory
order by Total_Revenue desc

--Find 10 worst performing products
select top 10
	p.product_key,
	p.product_name,
	p.category,
	p.subcategory,
	SUM(ISNULL(s.sales_amount,0))Total_Revenue
from gold.dim_products_cleaned as p
left join gold.fact_sales_cleaned as s
on p.product_key = s.product_key
group by p.product_key, p.product_name, p.category, p.subcategory
order by Total_Revenue asc

--Find 10 customers with the most orders and rank them
select top 10 with ties
	customer_key,
	first_name,
	last_name,
	Total_Orders,
	dense_rank() over(order by Total_Orders Desc)Customer_Rank
from(
select 
	s.customer_key,
	c.first_name,
	c.last_name,
	COUNT(distinct order_number) Total_Orders
from gold.fact_sales_cleaned as s
left join gold.dim_customers_cleaned as c
on s.customer_key = c.customer_key
group by s.customer_key, c.first_name, c.last_name) t1
order by Total_Orders desc

--Find total sales generated each year and calculate year-to-year changes
select 
	OrderDate,
	Total_Revenue,
	Total_Revenue - lag(Total_Revenue) over(order by OrderDate) Difference_From_Last_Year
from
(
select 
	DATETRUNC(YEAR,order_date)OrderDate,
	SUM(sales_amount)Total_Revenue
from gold.fact_sales_cleaned
group by DATETRUNC(YEAR,order_date)) t1
where OrderDate is not null
order by OrderDate asc

--Calculate month-over-month sales revenue and percentage growth.
select 
	OrderDate,
	Total_Revenue,
	round(cast((Total_Revenue - lag(Total_Revenue) over(order by OrderDate))as float)/ lag(Total_Revenue) over(order by OrderDate) * 100,2) Percentage_Growth
from
(
select 
	DATETRUNC(MONTH,order_date)OrderDate,
	SUM(sales_amount)Total_Revenue
from gold.fact_sales_cleaned
group by DATETRUNC(MONTH,order_date)) t1
where OrderDate is not null
order by OrderDate asc