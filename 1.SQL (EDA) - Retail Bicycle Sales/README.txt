Project Title: Retail Bicycle Sales - SQL EDA

Project Overview
It explores customer demographics, product categories, sales metrics, revenue distribution, 
and product and customer rankings to gain insights into sales performance.

DBMS: Microsoft SQL Server Management Studio

Dataset: [Data](./Data/)
	gold.dim_customers - Customer Information
	gold.dim_products - Products Information
	gold.fact_sales - Sales Transaction Information

1. Explored the database and the tables to familiarize with them before going into the work
 
2. Verified row count for each table
	1. gold.dim_customers - 18,484 rows
	2. gold.dim_products - 295 rows
	3. gold.fact_sales - 60,398 rows

3. Checked for duplicated keys for each table and found no duplication in any of them

4. Checked for NULLs/Blank Spaces and found:
	1. 17 Customers are missing their birthdate information
	2. 7 products are not in any category
	3. 7 products are not in any subcategory
	4. 7 products do not have maintenance information
	5. 19 sales records do not have their order date information
	6. 337 customers have 'n/a' as their country
	7. 15 customers have 'n/a' as their gender
	8. 17 products have 'n/a' as their product line
	9. There was not blank spaces in either of the tables

5. Checked for bad values and found nothing

6. Checked for foreign-key problems and found nothing

7. I did single table exploration and found these results:
	1. Yougest customers were 'Logan Anderson' and 'Roger Rai' both 27 years old (as of the last order date)
	2. Found distinct countries (Germany, United States, Australia, United Kingdom, Canada, France, Unknown)
	3. Earliest order date was '29/12/2010'
	4. Latest order date was '28/01/2014'
	5. There were 38 months of sales history
	6. 27,659 distinct orders were made
	7. 60,423 products were sold
	8. Average sales amount per record was 486
	9. Total sales amount was 29,356,250

8. I did business analysis using all the tables and found these result:
	1. United States was the country which generated the most sales '9,162,327'
	2. Canada was the country which generated the least sales among known countries '1,977,738' (customers with unknown country generated 226,820)
	3. Most sales were generated from 'Bikes' category
	4. 'Components' category did not generate sales
	5. 'Mountain-200 Black- 46' was the best performing product
	6. There were many products which did not generate sales
	7. 'Dalton Perez' and 'Mason Roberts' were the customers who ordered the most
	8. Best performing year was '2013' with a total revenue of '16,344,878' (2010 has only 3 days and 2014 only January, so they are not full years)
	
