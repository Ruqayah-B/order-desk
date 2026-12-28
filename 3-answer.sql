/* The answer. Try to find it with Error trace before you run this.
   A customer without a row in CustomerDiscounts leaves @Discount empty (NULL).
   Any sum with NULL is NULL, so @Total is empty and the INSERT fails. */
USE OrderDeskDemo;
GO
ALTER PROCEDURE dbo.usp_Order_Save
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

    SET @Total = @Price * @Quantity * (1 - ISNULL(@Discount, 0) / 100);

    INSERT INTO dbo.Orders (CustomerId, ProductId, Quantity, Total)
    VALUES (@CustomerId, @ProductId, @Quantity, @Total);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS OrderId;
END
GO
PRINT 'Fixed. Save the order again.';
GO
