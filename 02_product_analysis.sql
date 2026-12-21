
--- Section 2: Product performance

-- Q4. Which are the top 10 products by revenue?

/* Aggregated sales revenue by product using LineTotal,
representing individual sales order line revenue. Used TOP 10
and ORDER BY (revenue desc) to identify the 10 products
generating the greatest revenue. */

select top 10
	pp.ProductID,
	pp.name as ProductName,
	sum(sod.linetotal) as ProductTotalRevenue
from
	sales.SalesOrderDetail as sod
join Production.Product as pp on sod.ProductID = pp.ProductID
group by
	pp.ProductID,
	pp.name
order by
	ProductTotalRevenue desc;


-- Q5. Which product categories generate the most revenue?

/* Joined Production.Product, ProductSubcategory and ProductCategory to
Sales Order Details in order to aggregate revenue at category level
and compare the relative contributions. */

select
	pc.productcategoryid,
	pc.name as CategoryName,
	sum(sod.linetotal) as CategoryTotalRevenue
from
	Production.ProductCategory as pc
join Production.ProductSubcategory as psc on pc.ProductCategoryID = psc.ProductCategoryID
join Production.Product as pp on psc.ProductSubcategoryID = pp.ProductSubcategoryID
join sales.SalesOrderDetail as sod on pp.ProductID = sod.ProductID
group by 
	pc.productcategoryid,
	pc.name
order by
	CategoryTotalRevenue desc;


-- Q6. How do units sold compare with revenue contribution across products?

/* Used a CTE to calculate total units sold and revenue by product.
Used the SUM() OVER() window function to calculate total revenue
(across all products), thus allowing a % contribution calculation per
product relative to the total. */

with product_sales as (
select
	pp.productid,
	pp.name as ProductName,
	sum(sod.orderqty) as TotalUnitsSold,
	sum(sod.linetotal) as ProductTotalRevenue
from
	sales.SalesOrderDetail as sod
join Production.Product as pp on sod.ProductID = pp.ProductID
group by 
	pp.productid,
	pp.name
)

select
	productid,
	ProductName,
	TotalUnitsSold,
	ProductTotalRevenue,
	sum(producttotalrevenue) over () as TotalRevenue,
	(producttotalrevenue / sum(producttotalrevenue) over ()) * 100.0 as RevenueContribution
from
	product_sales
order by
	TotalUnitsSold desc;