USE WideWorldImporters;

-- 1. How many orders have been placed on 26th June 2015?

SELECT * FROM Sales.Orders;

SELECT COUNT(*) AS Orders
FROM Sales.Orders
WHERE OrderDate = '2015-06-26';

-- 2. What is the total transaction amount done by the client whose CustomerId is 1?

SELECT * FROM Sales.CustomerTransactions;

SELECT SUM(TransactionAmount) AS Total_Transaction
FROM Sales.CustomerTransactions
WHERE CustomerID = 1;

-- 3. What is the average tax amount given by each customer?

SELECT CustomerID, AVG(TaxAmount) AS Avg_Tax
FROM Sales.CustomerTransactions
GROUP BY CustomerID
ORDER BY CustomerID;

-- 4. Display all the details of the StockItemID “10”, last edited from 1st January 2013 to 31st December 2013

SELECT * FROM Sales.InvoiceLines;

SELECT * FROM Sales.InvoiceLines
WHERE StockItemID = 10 AND
LastEditedWhen >= '2013-01-01' AND
LastEditedWhen <= '2013-12-31' 
ORDER BY LastEditedWhen;

-- 5. Display the average unit price of all the StockItemIDs where the average line profit exceeds 150.

SELECT StockItemID, AVG(UnitPrice) AS Avg_Unit_Price
FROM Sales.InvoiceLines
GROUP BY StockItemID
HAVING AVG(LineProfit) > 150;

-- 6. Provide the complete address of the client by integrating DeliveryAddress lines 1 and 2 and PostalAddress.

SELECT * FROM Sales.Customers;

SELECT CONCAT (DeliveryAddressLine1,',', DeliveryAddressLine2,',', PostalAddressLine1,',', PostalAddressLine2) AS Client_Address
FROM Sales.Customers;

-- 7. Fetch all records for stock item names starting with USB.

SELECT * FROM Warehouse.StockItems;

SELECT * 
FROM Warehouse.StockItems 
WHERE UPPER(StockItemName) LIKE '%USB%';

-- 8. Round off the transaction amount to the nearest integer value.

SELECT * FROM Sales.CustomerTransactions;

SELECT ROUND(TransactionAmount, 0) AS Rounded_Transaction_Amount
FROM Sales.CustomerTransactions; 

-- 9. Who are the top 10 customers with the highest total purchase amount?

SELECT * FROM Sales.Customers;
SELECT * FROM Sales.Orders;
SELECT * FROM Sales.OrderLines;

SELECT TOP 10 Cu.CustomerID, Cu.CustomerName, SUM(Ol.Quantity * Ol.UnitPrice) AS Total_Purchase_Amount
FROM Sales.Customers AS Cu,
Sales.Orders AS O,
Sales.OrderLines AS Ol
WHERE Cu.CustomerID = O.CustomerID
AND O.OrderID = Ol.OrderID
GROUP BY Cu.CustomerID, Cu.CustomerName
ORDER BY Total_Purchase_Amount DESC;

-- 10.  What is the total transaction amount for each year?

SELECT * FROM Sales.CustomerTransactions;

SELECT YEAR(TransactionDate) AS The_Year, SUM(TransactionAmount) Transaction_Amount
FROM Sales.CustomerTransactions
GROUP BY YEAR(TransactionDate);

-- 11. How many customers have made more than 5 repeat purchases?

SELECT * FROM Sales.Orders;

SELECT COUNT(*) 
FROM (SELECT CustomerID 
FROM Sales.Orders  
GROUP BY CustomerID
HAVING COUNT(*) > 5) AS Repeat_Customers;

-- 12. How many stock items in the warehouse have a quantity on hand below the reorder level?

SELECT * FROM Warehouse.StockItemHoldings;

SELECT COUNT(StockItemID) AS Insufficient_ReOrderStock
FROM Warehouse.StockItemHoldings
WHERE QuantityOnHand < ReorderLevel;

-- 13. What is the total value of stock items held in the warehouse?

SELECT * FROM Warehouse.StockItems;
SELECT * FROM Warehouse.StockItemHoldings;

SELECT SUM(s1.UnitPrice * s2.QuantityOnHand) AS Stock_Total_Value
FROM Warehouse.StockItems AS s1,
Warehouse.StockItemHoldings AS s2
WHERE s1.StockItemID = s2.StockItemID;

-- 14. What is the average quantity on hand for each stock item name in the warehouse?

SELECT s1.StockItemName, AVG(s2.QuantityOnHand) AS Avg_Quantity_OnHand
FROM Warehouse.StockItems AS s1
JOIN Warehouse.StockItemHoldings AS s2
ON s1.StockItemID = s2.StockItemID
GROUP BY s1.StockItemName;

-- 15. Which stock item has the highest quantity on hand in the warehouse?
SELECT TOP 1 s1.StockItemName, s2.QuantityOnHand
FROM Warehouse.StockItems AS s1
JOIN Warehouse.StockItemHoldings AS s2
ON s1.StockItemID = s2.StockItemID
ORDER BY s2.QuantityOnHand DESC;

-- 16. What is the rank of each customer transaction based on the amount transacted for each transaction type?

SELECT * FROM Sales.CustomerTransactions;
SELECT * FROM [Application].TransactionTypes;


SELECT 
T.CustomerID, 
T.TransactionTypeID, 
T.TransactionAmount,
RANK() OVER(PARTITION BY T.TransactionTypeID ORDER BY T.TransactionAmount DESC) AS TransactionRank
FROM Sales.CustomerTransactions AS T,
[Application].TransactionTypes AS TT
WHERE T.TransactionTypeID = TT.TransactionTypeID;

-- 17. Retrieve the total sales revenue for each year and month, as well as the grand total for all years and months.

SELECT * FROM Sales.Orders;
SELECT * FROM Sales.OrderLines;

SELECT
YEAR(O.OrderDate) AS OrderYear,
MONTH(O.OrderDate) AS OrderMonth,
COUNT(*) AS TotalOrders
FROM Sales.Orders AS O,
Sales.OrderLines AS OL
WHERE O.OrderID = OL.OrderID
GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
WITH ROLLUP;

-- 18. Display the order details (orderID, customer name, orderDate) for all orders placed in the year 2015 and 
--in the month of May.

SELECT * FROM Sales.Orders;
SELECT * FROM Sales.Customers;

SELECT 
O.OrderID,
O.OrderDate,
C.CustomerName
FROM Sales.Orders AS O
INNER JOIN Sales.Customers AS C
ON O.CustomerID = C.CustomerID
WHERE YEAR(O.OrderDate) = 2015 AND MONTH(O.OrderDate) = 5;

-- 19. Create a transaction that updates the amount of a supplier transaction where SupplierTransactionID is 12345, 
-- an rollback the transaction.

SELECT * FROM Purchasing.SupplierTransactions;

BEGIN TRANSACTION

UPDATE Purchasing.SupplierTransactions 
SET AmountExcludingTax = 56789 - 56789 
WHERE SupplierTransactionID = 12345;

ROLLBACK TRANSACTION


-- 20. Retrieve the unique customer IDs between the Customers and Orders tables.

SELECT * FROM Sales.Customers;
SELECT * FROM Sales.Orders;

SELECT DISTINCT
C.CustomerID,
O.CustomerID
FROM Sales.Customers AS C
INNER JOIN Sales.Orders AS O
ON C.CustomerID = O.CustomerID;

-- 21. Retrieve the common customer IDs between the Customers and Orders tables.

SELECT
C.CustomerID,
O.CustomerID
FROM Sales.Customers AS C
INNER JOIN Sales.Orders AS O
ON C.CustomerID = O.CustomerID
WHERE C.CustomerID = O.CustomerID;

-- 22. Retrieve all products that are currently out of stock.

SELECT * 
FROM Warehouse.StockItems
WHERE QuantityPerOuter = 0;

-- 23. Retrieve the total number of orders placed by each customer.

SELECT * FROM Sales.Customers;
SELECT * FROM Sales.Orders;

SELECT C.CustomerID, C.CustomerName, COUNT(O.OrderID) AS TotalOrders
FROM Sales.Customers AS C
INNER JOIN Sales.Orders AS O
ON C.CustomerID = O.CustomerID
GROUP BY C.CustomerID, C.CustomerName
ORDER BY C.CustomerID;

-- 24. Retrieve the top 10 products with the highest unit price.

SELECT * FROM Warehouse.StockItems;

SELECT TOP 10
StockItemID, StockItemName, UnitPrice
FROM Warehouse.StockItems
ORDER BY UnitPrice DESC;

-- 25. Retrieve all products that have the word “blue” in their name.

SELECT * 
FROM Warehouse.StockItems
WHERE StockItemName LIKE '%blue%';

-- 26. Retrieve the total number of orders placed each month.

SELECT * FROM Sales.Orders;

SELECT COUNT(OrderID) TotalOrders, YEAR(OrderDate) Years, MONTH(OrderDate) Months
FROM Sales.Orders
GROUP BY YEAR(OrderDate), MONTH(OrderDate)
ORDER BY YEAR(OrderDate), MONTH(OrderDate);

-- 27. Retrieve the products with a unit price higher than the average unit price.

SELECT * FROM Warehouse.StockItems
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM Warehouse.StockItems);

-- 28. Retrieve the top 5 products with the highest sales quantity

SELECT * FROM Warehouse.StockItems;
SELECT * FROM Sales.OrderLines;

SELECT TOP 5
S.StockItemID,
S.StockItemName,
SUM(S.QuantityPerOuter) AS TotalSalesQuantity
FROM Warehouse.StockItems AS S 
INNER JOIN Sales.OrderLines AS O
ON S.StockItemID = O.StockItemID
GROUP BY S.StockItemID, S.StockItemName
ORDER BY SUM(S.QuantityPerOuter);


-- 29. Retrieve the customers who have not placed any orders.

SELECT * FROM Sales.Customers;
SELECT * FROM Sales.Orders;

SELECT 
C.CustomerID,
C.CustomerName
FROM Sales.Customers AS C
LEFT JOIN Sales.Orders AS O
ON C.CustomerID = O.CustomerID
WHERE O.CustomerID IS NULL;

-- 30. Retrieve the customers who have placed orders in the last 10 years.

SELECT *
FROM Sales.Customers AS C
WHERE EXISTS (
    SELECT 1
    FROM Sales.Orders AS O
    WHERE O.CustomerID = C.CustomerID
    AND O.OrderDate >= DATEADD(YEAR, -10, GETDATE())
);





