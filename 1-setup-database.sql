/* Order Desk: a small sample database. Open in SSMS and press F5.
   Safe to run again: it only rebuilds its own database, OrderDeskDemo. */
IF DB_ID(N'OrderDeskDemo') IS NULL
    CREATE DATABASE OrderDeskDemo;
GO
USE OrderDeskDemo;
GO
DROP PROCEDURE IF EXISTS dbo.usp_Order_Save;
DROP PROCEDURE IF EXISTS dbo.usp_Order_List;
DROP PROCEDURE IF EXISTS dbo.usp_Customer_List;
DROP PROCEDURE IF EXISTS dbo.usp_Product_List;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.CustomerDiscounts;
DROP TABLE IF EXISTS dbo.Products;
DROP TABLE IF EXISTS dbo.Customers;
GO
CREATE TABLE dbo.Customers (
    CustomerId   INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName NVARCHAR(80) NOT NULL
);
CREATE TABLE dbo.CustomerDiscounts (
    CustomerId      INT PRIMARY KEY REFERENCES dbo.Customers (CustomerId),
    DiscountPercent DECIMAL(5,2) NOT NULL
);
CREATE TABLE dbo.Products (
    ProductId   INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(80) NOT NULL,
    Price       DECIMAL(10,2) NOT NULL
);
CREATE TABLE dbo.Orders (
    OrderId    INT IDENTITY(1001,1) PRIMARY KEY,
    CustomerId INT NOT NULL REFERENCES dbo.Customers (CustomerId),
    ProductId  INT NOT NULL REFERENCES dbo.Products (ProductId),
    Quantity   INT NOT NULL,
    Total      DECIMAL(10,2) NOT NULL,
    OrderDate  DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
INSERT INTO dbo.Customers (CustomerName)
VALUES (N'Najd Trading'), (N'Coral Cafe'), (N'Palm Bookshop'), (N'Blue Door Studio');
INSERT INTO dbo.CustomerDiscounts (CustomerId, DiscountPercent)
VALUES (1, 10), (2, 5);
INSERT INTO dbo.Products (ProductName, Price)
VALUES (N'Office chair', 420), (N'Standing desk', 1350), (N'Desk lamp', 95), (N'Monitor arm', 260);
INSERT INTO dbo.Orders (CustomerId, ProductId, Quantity, Total)
VALUES (1, 1, 4, 1512), (2, 3, 6, 541.50), (1, 2, 1, 1215);
GO
CREATE PROCEDURE dbo.usp_Customer_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CustomerId, CustomerName FROM dbo.Customers ORDER BY CustomerName;
END
GO
CREATE PROCEDURE dbo.usp_Product_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ProductId, ProductName, Price FROM dbo.Products ORDER BY ProductName;
END
GO
CREATE PROCEDURE dbo.usp_Order_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  o.OrderId, c.CustomerName, p.ProductName, o.Quantity, o.Total, o.OrderDate
    FROM    dbo.Orders o
    JOIN    dbo.Customers c ON c.CustomerId = o.CustomerId
    JOIN    dbo.Products  p ON p.ProductId  = o.ProductId
    ORDER BY o.OrderId DESC;
END
GO
CREATE PROCEDURE dbo.usp_Order_Save
    @CustomerId INT,
    @ProductId  INT,
    @Quantity   INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Price    DECIMAL(10,2),
            @Discount DECIMAL(5,2),
            @Total    DECIMAL(10,2);

    SELECT @Price = Price
    FROM   dbo.Products
    WHERE  ProductId = @ProductId;

    SELECT @Discount = DiscountPercent
    FROM   dbo.CustomerDiscounts
    WHERE  CustomerId = @CustomerId;

    SET @Total = @Price * @Quantity * (1 - @Discount / 100);

    INSERT INTO dbo.Orders (CustomerId, ProductId, Quantity, Total)
    VALUES (@CustomerId, @ProductId, @Quantity, @Total);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS OrderId;
END
GO
PRINT 'OrderDeskDemo is ready.';
GO
