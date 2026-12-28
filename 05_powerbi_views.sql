

-- AdventureWorks | Power BI Reporting Views
-- Central fact table and supporting dimension views.
--
-- FactSales: One row per sales order line (shipped orders only). Cost is taken from cost history at the order date.
-- DimProduct: Product, subcategory and category attributes.
-- DimCustomer: Individual and business customer attributes.
-- DimSalesperson: Salesperson details and sales targets.
-- DimTerritory: Geographic territory attributes.


-- VIEW 1: FactSales
-- Central sales fact table


CREATE OR ALTER VIEW dbo.vw_FactSales
AS
SELECT
    soh.SalesOrderID,
    sod.SalesOrderDetailID,
    CAST(soh.OrderDate AS date) AS OrderDate,
    soh.CustomerID,
    sod.ProductID,
    soh.SalesPersonID,
    soh.TerritoryID,
    soh.OnlineOrderFlag,
    soh.CurrencyRateID,
    sod.OrderQty,
    sod.UnitPrice,
    sod.UnitPriceDiscount,
    sod.LineTotal AS SalesRevenue,
    COALESCE(pch.StandardCost, p.StandardCost) AS UnitCost,
    sod.OrderQty * COALESCE(pch.StandardCost, p.StandardCost) AS TotalCost
FROM Sales.SalesOrderHeader soh
inner join Sales.SalesOrderDetail sod
    ON soh.SalesOrderID = sod.SalesOrderID
inner join Production.Product p
    ON sod.ProductID = p.ProductID
outer apply (
    SELECT TOP (1) h.StandardCost
    FROM Production.ProductCostHistory h
    WHERE h.ProductID = sod.ProductID
        and h.StartDate <= soh.OrderDate
        and (h.EndDate IS NULL OR h.EndDate >= soh.OrderDate)
    ORDER BY h.StartDate DESC
) pch
WHERE soh.Status = 5;

GO



-- VIEW 2: DimProduct
-- Product, subcategory and category attributes


CREATE OR ALTER VIEW dbo.vw_DimProduct
AS
SELECT
    p.ProductID,
    p.Name AS ProductName,
    p.ProductNumber,
    p.ListPrice,
    p.StandardCost,
    ps.Name AS SubcategoryName,
    pc.Name AS CategoryName
FROM
    Production.Product p
left join
    Production.ProductSubcategory ps
        ON p.ProductSubcategoryID = ps.ProductSubcategoryID
left join
    Production.ProductCategory pc
        ON ps.ProductCategoryID = pc.ProductCategoryID;

GO



-- VIEW 3: DimCustomer
-- Individual and business customer attributes


CREATE OR ALTER VIEW dbo.vw_DimCustomer
AS
SELECT
    c.CustomerID,
    CASE
        WHEN c.StoreID IS NOT NULL THEN COALESCE(s.Name, 'Unknown')
        ELSE COALESCE(
            NULLIF(
                LTRIM(RTRIM(CONCAT(p.FirstName, ' ', p.LastName))),
                ''
            ),
            'Unknown'
        )
    END AS CustomerName,
    CASE
        WHEN c.StoreID IS NOT NULL THEN 'Business'
        WHEN c.PersonID IS NOT NULL THEN 'Individual'
        ELSE 'Unknown'
    END AS CustomerType,
    p.PersonType
FROM
    Sales.Customer c
left join
    Person.Person p
        ON c.PersonID = p.BusinessEntityID
left join
    Sales.Store s
        ON c.StoreID = s.BusinessEntityID;

GO


-- VIEW 4: DimSalesperson
-- Salesperson details and sales targets


CREATE OR ALTER VIEW dbo.vw_DimSalesperson
AS
SELECT
    sp.BusinessEntityID AS SalesPersonID,
    CONCAT(p.FirstName, ' ', p.LastName) AS SalesPersonName,
    sp.SalesQuota,
    sp.Bonus,
    sp.CommissionPct
FROM
    Sales.SalesPerson sp
inner join
    HumanResources.Employee e
        ON sp.BusinessEntityID = e.BusinessEntityID
inner join
    Person.Person p
        ON e.BusinessEntityID = p.BusinessEntityID;

GO


-- VIEW 5: DimTerritory
-- Geographic territory attributes

CREATE OR ALTER VIEW dbo.vw_DimTerritory
AS
SELECT
    st.TerritoryID,
    st.Name AS TerritoryName,
    st.CountryRegionCode,
    st.[Group] AS TerritoryGroup,
    cr.Name AS CountryName
FROM
    Sales.SalesTerritory st
left join
    Person.CountryRegion cr
        ON st.CountryRegionCode = cr.CountryRegionCode;

GO