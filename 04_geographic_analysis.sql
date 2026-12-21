
--- Section 4: Geographic and commercial performance

-- Q10. Which sales territories generate the most revenue?

/* Aggregated total revenue by sales territory and calculated the
% contribution per territory relative to total revenue. Used a
subquery in the SELECT to establish total revenue. */

select
	st.name as TerritoryName,
	sum(subtotal) as TotalRevenue,
	sum(subtotal) /
		(select sum(subtotal)
		from
		sales.SalesOrderHeader) * 100.0 as RevenuePercentage
from
	sales.SalesOrderHeader soh
join
	sales.SalesTerritory st on soh.TerritoryID = st.TerritoryID
group by
	st.name
order by
	TotalRevenue desc;


-- Q11. How does revenue differ between online and salesperson-assisted sales?

/* Compared revenue, order volume and average order value across
sales channels (online, sales-person assisted, unknown). Used a 
CASE statement to classify orders into a channel, then aggregated
results to compare performance per channel. */

select
	sum(subtotal) as TotalRevenue,
	count(salesorderid) as OrderVolume,
	avg(subtotal) as AvgOrderValue,
	case
		when onlineorderflag = 1 then 'online'
		when onlineorderflag = 0 then 'salesperson-assisted'
		when onlineorderflag is null then 'unknown'
		end as SalesChannel
from
	sales.SalesOrderHeader
group by
	case
		when onlineorderflag = 1 then 'online'
		when onlineorderflag = 0 then 'salesperson-assisted'
		when onlineorderflag is null then 'unknown'
		end
order by
	TotalRevenue desc;



-- Q12. Which sales territories have experienced the strongest revenue growth?

/* Used CTEs to aggregate revenue by sales territory and fiscal year (July - June).
Used the LAG() window function partitioned by territory name to retrieve revenue
from the previous year. Calculated the annual net dif and YoY % growth per
territory. */

with annual_sales as (
select
	st.territoryid,
	st.name as TerritoryName,
	sum(subtotal) as AnnualRevenue,
	year(dateadd(month, 6, orderdate)) as FiscalYear
from
	sales.SalesOrderHeader soh
join
	sales.SalesTerritory st on soh.TerritoryID = st.TerritoryID
group by
	st.territoryid,
	st.name,
	year(dateadd(month, 6, orderdate))
),

previous_year as (
select
	TerritoryName,
	FiscalYear,
	AnnualRevenue,
	lag(AnnualRevenue) over (partition by TerritoryName order by FiscalYear) as PreviousYearRevenue
from
	annual_sales
)

select
	TerritoryName,
	FiscalYear,
	AnnualRevenue,
	AnnualRevenue - PreviousYearRevenue as DifonPrevYear,
	(AnnualRevenue - PreviousYearRevenue) / nullif(PreviousYearRevenue, 0) * 100.0 as YoYPercentageGrowth
from
	previous_year
order by
	TerritoryName,
	FiscalYear asc;