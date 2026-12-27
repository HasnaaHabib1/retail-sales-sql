

CREATE DATABASE CentralSuperstoreDB;

USE CentralSuperstoreDB;

CREATE TABLE Customers (
    CustomerID NVARCHAR(50) NOT NULL,
    CustomerName NVARCHAR(150) NOT NULL,
    Segment NVARCHAR(50) NOT NULL,

    CONSTRAINT Customers_PK PRIMARY KEY (CustomerID)
);


CREATE TABLE StateRegions (
    State NVARCHAR(100) NOT NULL,
    Region NVARCHAR(50) NOT NULL,

    CONSTRAINT StateRegions_PK PRIMARY KEY (State)
);





CREATE TABLE Locations (
    PostalCode NVARCHAR(20) NOT NULL,
    State NVARCHAR(100) NOT NULL,
    Country NVARCHAR(100) NOT NULL,
    City NVARCHAR(100) NOT NULL,

    CONSTRAINT Locations_PK PRIMARY KEY (PostalCode),

    CONSTRAINT State_FK FOREIGN KEY (State)
        REFERENCES StateRegions(State)
);


CREATE TABLE Subcategories (
    SubCategory NVARCHAR(100) NOT NULL,
    Category NVARCHAR(100) NOT NULL,

    CONSTRAINT Subcategories_PK PRIMARY KEY (SubCategory)
);


CREATE TABLE Products (
    ProductKey INT IDENTITY(1,1) NOT NULL,
    ProductName NVARCHAR(255) NOT NULL,
    ProductID NVARCHAR(50) NOT NULL,
    SubCategory NVARCHAR(100) NOT NULL,

    CONSTRAINT Products_PK PRIMARY KEY (ProductKey),

    CONSTRAINT Product_FK FOREIGN KEY (SubCategory)
        REFERENCES Subcategories(SubCategory)
);



CREATE TABLE Orders (
    OrderID NVARCHAR(50) NOT NULL,
    OrderDate DATE NOT NULL,
    ShipDate DATE NOT NULL,
    ShipMode NVARCHAR(50) NOT NULL,
    CustomerID NVARCHAR(50) NOT NULL,
    PostalCode NVARCHAR(20) NOT NULL,

    CONSTRAINT Orders_PK PRIMARY KEY (OrderID),

    CONSTRAINT Customer_FK FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),

    CONSTRAINT Location_FK FOREIGN KEY (PostalCode)
        REFERENCES Locations(PostalCode),

    CONSTRAINT Date_CK CHECK (ShipDate >= OrderDate)
);




CREATE TABLE OrderDetails (
    RowID INT NOT NULL,
    Quantity INT NOT NULL,
    Sales DECIMAL(18,4) NOT NULL,
    Discount DECIMAL(5,4) NOT NULL,
    Profit DECIMAL(18,4) NOT NULL,
    OrderID NVARCHAR(50) NOT NULL,
    ProductKey INT NOT NULL,

    CONSTRAINT OrderDetails_PK PRIMARY KEY (RowID),

    CONSTRAINT Order_FK FOREIGN KEY (OrderID)
        REFERENCES Orders(OrderID),

    CONSTRAINT ProductDetails_FK FOREIGN KEY (ProductKey)
        REFERENCES Products(ProductKey),

    CONSTRAINT Quantity_CK CHECK (Quantity > 0),
    CONSTRAINT Sales_CK CHECK (Sales >= 0),
    CONSTRAINT Discount_CK CHECK (Discount BETWEEN 0 AND 1)
);



INSERT INTO Customers (CustomerID, CustomerName, Segment)
SELECT DISTINCT
    Customer_ID,
    Customer_Name,
    Segment
FROM Central_Superstore;

INSERT INTO StateRegions (State, Region)
SELECT DISTINCT
    State,
    Region
FROM Central_Superstore;


INSERT INTO Locations (PostalCode, State, Country, City)
SELECT DISTINCT
    Postal_Code,
    State,
    Country,
    City
FROM Central_Superstore;


INSERT INTO Subcategories (SubCategory, Category)
SELECT DISTINCT
    Sub_Category,
    Category
FROM Central_Superstore;



INSERT INTO Products (ProductName, ProductID, SubCategory)
SELECT DISTINCT
    Product_Name,
    Product_ID,
    Sub_Category
FROM Central_Superstore;


INSERT INTO Orders (OrderID, OrderDate, ShipDate, ShipMode, CustomerID, PostalCode)
SELECT DISTINCT
    Order_ID,
    Order_Date,
    Ship_Date,
    Ship_Mode,
    Customer_ID,
    Postal_Code
FROM Central_Superstore;


INSERT INTO OrderDetails (RowID, Quantity, Sales, Discount, Profit, OrderID, ProductKey)
SELECT
    S.Row_ID,
    S.Quantity,
    S.Sales,
    S.Discount,
    S.Profit,
    S.Order_ID,
    P.ProductKey
FROM Central_Superstore AS S
INNER JOIN Products AS P
    ON S.Product_ID = P.ProductID
    AND S.Product_Name = P.ProductName
    AND S.Sub_Category = P.SubCategory;


SELECT 'Customers' AS TableName, COUNT(*) AS TotalRows
FROM Customers



SELECT 'Locations', COUNT(*)
FROM Locations



SELECT 'Subcategories', COUNT(*)
FROM Subcategories


SELECT 'Products', COUNT(*)
FROM Products



SELECT 'Orders', COUNT(*)
FROM Orders


SELECT 'OrderDetails', COUNT(*)
FROM OrderDetails;

SELECT
    COUNT(*) AS TotalRecords,
    SUM(Quantity) AS TotalQuantity,
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    AVG(Discount) AS AverageDiscount
FROM OrderDetails;


SELECT O.*
FROM Orders AS O
LEFT JOIN Customers AS C
    ON O.CustomerID = C.CustomerID
WHERE C.CustomerID IS NULL;

SELECT O.*
FROM Orders AS O
LEFT JOIN Locations AS L
    ON O.PostalCode = L.PostalCode
WHERE L.PostalCode IS NULL;


SELECT P.*
FROM Products AS P
LEFT JOIN Subcategories AS S
    ON P.SubCategory = S.SubCategory
WHERE S.SubCategory IS NULL;


SELECT OD.*
FROM OrderDetails AS OD
LEFT JOIN Orders AS O
    ON OD.OrderID = O.OrderID
WHERE O.OrderID IS NULL;



SELECT OD.*
FROM OrderDetails AS OD
LEFT JOIN Products AS P
    ON OD.ProductKey = P.ProductKey
WHERE P.ProductKey IS NULL;


---- Sales by State
SELECT
    SR.State,
    SR.Region,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
INNER JOIN Locations AS L
    ON O.PostalCode = L.PostalCode
INNER JOIN StateRegions AS SR
    ON L.State = SR.State
GROUP BY
    SR.State,
    SR.Region
ORDER BY TotalSales DESC;

----- Most Profitable Cities
SELECT
    L.City,
    L.State,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
INNER JOIN Locations AS L
    ON O.PostalCode = L.PostalCode
GROUP BY
    L.City,
    L.State
ORDER BY TotalProfit DESC;


---- Sales and Profit by Customer Segment
SELECT
    C.Segment,
    COUNT(DISTINCT C.CustomerID) AS TotalCustomers,
    COUNT(DISTINCT O.OrderID) AS TotalOrders,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
INNER JOIN Customers AS C
    ON O.CustomerID = C.CustomerID
GROUP BY C.Segment
ORDER BY TotalSales DESC;


---- Monthly Sales Trends
SELECT
    YEAR(O.OrderDate) AS SalesYear,
    MONTH(O.OrderDate) AS SalesMonth,
    DATENAME(MONTH, O.OrderDate) AS MonthName,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
GROUP BY
    YEAR(O.OrderDate),
    MONTH(O.OrderDate),
    DATENAME(MONTH, O.OrderDate)
ORDER BY
    SalesYear,
    SalesMonth;


----- Discount by Category
SELECT
    S.Category,
    AVG(OD.Discount) AS AverageDiscount,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Products AS P
    ON OD.ProductKey = P.ProductKey
INNER JOIN Subcategories AS S
    ON P.SubCategory = S.SubCategory
GROUP BY S.Category
ORDER BY AverageDiscount DESC;


----- States with Negative Profit
SELECT
    SR.State,
    SR.Region,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
INNER JOIN Locations AS L
    ON O.PostalCode = L.PostalCode
INNER JOIN StateRegions AS SR
    ON L.State = SR.State
GROUP BY
    SR.State,
    SR.Region
HAVING SUM(OD.Profit) < 0
ORDER BY TotalProfit ASC;


------ State Performance Classification
SELECT
    SR.State,
    SR.Region,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit,
    CASE
        WHEN SUM(OD.Profit) > 0 THEN 'Profitable'
        WHEN SUM(OD.Profit) < 0 THEN 'Loss-Making'
        ELSE 'Break-Even'
    END AS PerformanceStatus
FROM OrderDetails AS OD
INNER JOIN Orders AS O
    ON OD.OrderID = O.OrderID
INNER JOIN Locations AS L
    ON O.PostalCode = L.PostalCode
INNER JOIN StateRegions AS SR
    ON L.State = SR.State
GROUP BY
    SR.State,
    SR.Region
ORDER BY TotalProfit DESC;


---- Products with Above-Average Sales
SELECT
    P.ProductName,
    SUM(OD.Sales) AS TotalSales
FROM Products AS P
INNER JOIN OrderDetails AS OD
    ON P.ProductKey = OD.ProductKey
GROUP BY
    P.ProductKey,
    P.ProductName
HAVING SUM(OD.Sales) > (
    SELECT AVG(ProductSales)
    FROM (
        SELECT
            SUM(Sales) AS ProductSales
        FROM OrderDetails
        GROUP BY ProductKey
    ) AS ProductTotals
)
ORDER BY TotalSales DESC;


-----  Sales and Profitability KPIs
SELECT
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    AVG(Profit) AS AverageProfitPerOrderLine,
    MAX(Sales) AS MaximumSales,
    AVG(Discount) * 100 AS AverageDiscountPercentage
FROM OrderDetails;


----- Order-Level Profitability Analysis
SELECT
    AVG(OrderProfit) AS AverageProfitPerOrder,
    MAX(OrderSales) AS HighestOrderSales
FROM (
    SELECT
        O.OrderID,
        SUM(OD.Profit) AS OrderProfit,
        SUM(OD.Sales) AS OrderSales
    FROM Orders AS O
    INNER JOIN OrderDetails AS OD
        ON O.OrderID = OD.OrderID
    GROUP BY O.OrderID
) AS OrderTotals;



----- Sales Performance by Shipping Mode
SELECT
    O.ShipMode,
    COUNT(DISTINCT O.OrderID) AS TotalOrders,
    SUM(OD.Sales) AS TotalSales,
    SUM(OD.Profit) AS TotalProfit
FROM Orders AS O
INNER JOIN OrderDetails AS OD
    ON O.OrderID = OD.OrderID
GROUP BY O.ShipMode
ORDER BY TotalOrders DESC;


---- Products Without Sales
SELECT
    P.ProductKey,
    P.ProductName,
    P.ProductID
FROM Products AS P
LEFT JOIN OrderDetails AS OD
    ON P.ProductKey = OD.ProductKey
WHERE OD.ProductKey IS NULL;

---- Order Value Classification
SELECT
    O.OrderID,
    SUM(OD.Sales) AS OrderTotal,
    CASE
        WHEN SUM(OD.Sales) > 500 THEN 'High Value'
        WHEN SUM(OD.Sales) >= 200 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS OrderCategory
FROM Orders AS O
INNER JOIN OrderDetails AS OD
    ON O.OrderID = OD.OrderID
GROUP BY O.OrderID
ORDER BY OrderTotal DESC;



----- Order Date Range Analysis
SELECT
    MIN(OrderDate) AS FirstOrderDate,
    MAX(OrderDate) AS LastOrderDate,
    DATEDIFF(DAY, MIN(OrderDate), MAX(OrderDate)) AS TotalDays
FROM Orders;


----- Product Count by Category
SELECT
    S.Category,
    COUNT(P.ProductKey) AS TotalProducts
FROM Subcategories AS S
INNER JOIN Products AS P
    ON S.SubCategory = P.SubCategory
GROUP BY S.Category
ORDER BY TotalProducts DESC;

