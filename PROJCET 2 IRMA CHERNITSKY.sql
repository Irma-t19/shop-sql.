---IRMA CHERNITSKY--

---תרגיל 1---

WITH Y AS (
   SELECT
       YEAR(i.InvoiceDate) AS YearNum,
	   SUM(il.ExtendedPrice - il.TaxAmount) AS IncomePerYear,
	   COUNT(DISTINCT MONTH(i.InvoiceDate)) AS DistinctMounths
   FROM Sales.Invoices AS i
   JOIN Sales.InvoiceLines AS il ON il.InvoiceID = i.InvoiceID
   WHERE i.IsCreditNote = 0
   AND i.InvoiceDate >= '2013-01-01'
   AND i.InvoiceDate < '2017-01-01'
   GROUP BY YEAR (i.InvoiceDate)),

F AS ( 
   SELECT YearNum, IncomePerYear, DistinctMounths,
      (IncomePerYear * 1.0 / NULLIF (DistinctMounths,0)) * 12 AS YearlyLinearIncome 
   FROM Y)

SELECT 
     f.YearNum as [Year],
	 CAST (f.IncomePerYear AS decimal(18,2)) AS [Income Per Year],
	 f.DistinctMounths AS [Number of Dstinct Mounths],
	 CAST(f.YearlyLinearIncome  AS DECIMAL(18,2)) AS [Yearly Linear Income],
	 CAST(
	     CASE 
		    WHEN p.YearlyLinearIncome IS NULL THEN NULL
			ELSE ((f.YearlyLinearIncome - p.YearlyLinearIncome) / NULLIF(p.YearlyLinearIncome,0)) * 100
		END
		AS decimal (5,2)) AS [Growth Rate]
FROM F AS f
LEFT JOIN F AS p ON p.YearNum = f.YearNum - 1
ORDER BY [Year];



---תרגיל 2---

WITH Q AS (
      SELECT 
	       YEAR (i.InvoiceDate) AS TheYear,
		   DATEPART (QUARTER, i.InvoiceDate) AS TheQuarter,
		   c.CustomerName,
		   SUM (il.ExtendedPrice - il.TaxAmount) AS IncomePerYear
	  FROM Sales.Invoices AS i
	  JOIN Sales.InvoiceLines AS il ON il.InvoiceID = i.InvoiceID
	  JOIN Sales.Customers AS c ON c.CustomerID = i.CustomerID
	  WHERE i.IsCreditNote = 0
	  GROUP BY YEAR(i.InvoiceDate), DATEPART(QUARTER, i.InvoiceDate), c.CustomerName),
R AS (
     SELECT 
	      q.*,
		  DENSE_RANK() OVER (
		           PARTITION BY q.TheYear, q.TheQuarter
				   ORDER BY q.IncomePerYear DESC
		  ) AS DNR
	 FROM Q AS q)
SELECT TheYear, TheQuarter, CustomerName, IncomePerYear, DNR
FROM R
WHERE DNR <= 5
ORDER BY TheYear, TheQuarter, DNR, IncomePerYear DESC;



---תרגיל 3---

SELECT TOP 10
     si.StockItemID, 
	 si.StockItemName, 
	 SUM(il.ExtendedPrice - il.TaxAmount) AS TotalProfit
FROM Sales.InvoiceLines AS il
JOIN Warehouse.StockItems AS si ON si.StockItemID = il.StockItemID
GROUP BY si.StockItemID, si.StockItemName
ORDER BY TotalProfit DESC;



---תרגיל 4---
WITH S AS (
   SELECT 
          s.StockItemID,
	      s.StockItemName,
	      s.UnitPrice,
		  s.RecommendedRetailPrice,
	      CAST (s.RecommendedRetailPrice - s.UnitPrice AS decimal(18,2)) AS NominalProfit
   FROM Warehouse.StockItems AS s
   WHERE s.ValidTo > GETDATE()
)
SELECT ROW_NUMBER() OVER (ORDER BY NominalProfit DESC) AS Rn, StockItemID,
       StockItemName, UnitPrice, RecommendedRetailPrice, NominalProfit,
	   DENSE_RANK() OVER (ORDER BY NominalProfit DESC) AS DNR
FROM S
ORDER BY Rn;


---תרגיל 5---

SELECT  CONCAT(s.SupplierID, ' - ', s.SupplierName) AS SupplierDetails,
       STRING_AGG(CAST(si.StockItemID AS varchar(20)) + ' ' + si.StockItemName, ' / ') 
	   WITHIN  GROUP (ORDER BY si.stockItemID) AS ProductDetails
FROM Purchasing.Suppliers AS s
JOIN Warehouse.StockItems AS si ON si.SupplierID = s.SupplierID
GROUP BY s.SupplierID, s.SupplierName
ORDER BY s.SupplierID;


---תרגיל 6---

SELECT TOP (5)
        c.CustomerID, ci.CityName, co.CountryName, co.Continent, co.Region, FORMAT(SUM(il.ExtendedPrice), 'N2') AS TotalExtendedPrice
FROM Sales.Customers AS c
JOIN Sales.Invoices AS i ON i.CustomerID = c.CustomerID
JOIN Sales.InvoiceLines AS il ON il.InvoiceID = i.InvoiceID
JOIN Application.Cities AS ci ON c.DeliveryCityID = ci.CityID
JOIN Application.StateProvinces AS sp ON ci.StateProvinceID = sp.StateProvinceID
JOIN Application.Countries AS co ON sp.CountryID = co.CountryID
WHERE i.IsCreditNote = 0
GROUP BY c.CustomerID, ci.CityName, co.CountryName, co.Continent, co.Region
ORDER BY SUM (il.ExtendedPrice) DESC;



---תרגיל 7----

WITH M AS (  
    SELECT
        YEAR(o.OrderDate)  AS OrderYear,
        MONTH(o.OrderDate) AS OrderMonth,
        SUM(ol.Quantity * ol.UnitPrice) AS MonthlyTotal
    FROM Sales.Orders AS o
    JOIN Sales.OrderLines AS ol ON ol.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
),
C AS (      
    SELECT
        OrderYear,
        OrderMonth,
        MonthlyTotal,
        SUM(MonthlyTotal) OVER (
            PARTITION BY OrderYear
            ORDER BY OrderMonth
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS CumulativeTotal
    FROM M
),
FIN AS (     
    SELECT
        OrderYear,
        COALESCE(CAST(OrderMonth AS varchar(10)), 'Grand Total') AS OrderMonthLabel,
        CONVERT(varchar(32), CAST(MonthlyTotal     AS money), 1) AS MonthlyTotalTxt,
        CONVERT(varchar(32), CAST(CumulativeTotal  AS money), 1) AS CumulativeTotalTxt,
        ISNULL(OrderMonth, 99) AS MonthOrder
    FROM C

    UNION ALL

    SELECT
        OrderYear,
        'Grand Total' AS OrderMonthLabel,
        CONVERT(varchar(32), CAST(SUM(MonthlyTotal) AS money), 1) AS MonthlyTotalTxt,
        CONVERT(varchar(32), CAST(SUM(MonthlyTotal) AS money), 1) AS CumulativeTotalTxt,
        99 AS MonthOrder
    FROM M
    GROUP BY OrderYear
)
SELECT
    OrderYear,
    OrderMonthLabel AS OrderMonth,
    MonthlyTotalTxt AS MonthlyTotal,
    CumulativeTotalTxt AS CumulativeTotal
FROM FIN
ORDER BY OrderYear, MonthOrder;


----תרגיל 8----

SELECT MONTH (o.OrderDate) AS OrderMonth,
       SUM(CASE WHEN YEAR(o.OrderDate) = 2013 THEN 1 ELSE 0 END) AS [2013],
	   SUM(CASE WHEN YEAR(o.OrderDate) = 2014 THEN 1 ELSE 0 END) AS [2014],
	   SUM(CASE WHEN YEAR(o.OrderDate) = 2015 THEN 1 ELSE 0 END) AS [2015],
	   SUM(CASE WHEN YEAR(o.OrderDate) = 2016 THEN 1 ELSE 0 END) AS [2016]
FROM Sales.Orders AS o
GROUP BY MONTH(O.OrderDate)
ORDER BY OrderMonth;


 ---תרגיל 9----

WITH OrdersWithPrev AS 
( 
    SELECT o.CustomerID,
	       c.CustomerName, 
		   o.OrderDate, 
		   (SELECT MAX(o2.OrderDate)
		    FROM Sales.Orders AS o2
			WHERE o2.CustomerID = o.CustomerID AND o2.OrderDate < o.OrderDate
		   ) AS PreviousOrderDate
	FROM Sales.Orders AS o
	JOIN Sales.Customers AS c ON c.CustomerID = o.CustomerID
	WHERE o.OrderDate >= '2013-01-01' AND o.OrderDate <='2016-05-31'
),
Gaps AS (
     SELECT CustomerID, CustomerName, OrderDate, PreviousOrderDate,
	        CASE 
			     WHEN PreviousOrderDate IS NULL THEN NULL
			     ELSE DATEDIFF(DAY, PreviousOrderDate, OrderDate)
			END AS DaysSinceLastOrder
	 FROM OrdersWithPrev
),
AvgGaps AS (
        SELECT CustomerID, AVG (CAST(DaysSinceLastOrder AS float)) AS AvgDaysBetweenOrders
		FROM Gaps
		WHERE DaysSinceLastOrder IS NOT NULL
		GROUP BY CustomerID
)
SELECT g.CustomerID, g.CustomerName, g.OrderDate, g.PreviousOrderDate, g.DaysSinceLastOrder,
       CAST(a.AvgDaysBetweenOrders AS decimal(10,2)) AS AvgDaysBetweenOrders,
	   CASE 
	        WHEN g.DaysSinceLastOrder IS NULL THEN 'Active'
			WHEN g.DaysSinceLastOrder > 2 * a.AvgDaysBetweenOrders THEN 'Potential Churn'
			ELSE 'Active'
		END AS CustomerStatus
FROM Gaps AS g
JOIN AvgGaps AS a ON a.CustomerID = g.CustomerID
ORDER BY g.CustomerID, g.OrderDate;


 ----תרגיל 10---

 WITH CanonCustomers AS (
       SELECT cat.CustomerCategoryName,
	          CASE
			        WHEN UPPER(LTRIM(RTRIM(c.CustomerName))) LIKE 'TAILSPIN%' THEN 'Tailspin'
					WHEN UPPER(LTRIM(RTRIM(c.CustomerName))) LIKE 'WINGTIP%' THEN 'Wingtip'
					ELSE c.CustomerName
				END AS canonName 
	   FROM Sales.Customers c
	   JOIN Sales.CustomerCategories cat ON cat.CustomerCategoryID = c.CustomerCategoryID
	   WHERE c.BillToCustomerID = c.CustomerID
	   GROUP BY cat.CustomerCategoryName,
	            CASE
				    WHEN UPPER(LTRIM(RTRIM(c.CustomerName))) LIKE 'TAILSPIN%' THEN 'Tailspin'
					WHEN UPPER(LTRIM(RTRIM(c.CustomerName))) LIKE 'WINGTIP%' THEN 'Wingtip'
					ELSE c.CustomerName
				END
 ),
CatCounts AS (
       SELECT CustomerCategoryName, 
	          COUNT(*) AS CustomerCOUNT
	   FROM CanonCustomers
	   GROUP BY CustomerCategoryName
),
WithTotalS AS (
       SELECT CustomerCategoryName, CustomerCOUNT, 
	          SUM(CustomerCOUNT) OVER () AS TotalCustCount
	   FROM CatCounts 
)
SELECT CustomerCategoryName, CustomerCOUNT, TotalCustCount,
       FORMAT(CAST(CustomerCOUNT AS float) / NULLIF (CAST(TotalCustCount AS float),0),'P2') AS DistributionFactor
FROM WithTotalS 
ORDER BY CustomerCategoryName;
