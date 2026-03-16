USE AdventureWorks2022;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER trg_DiscountValidation
ON Sales.SalesOrderDetail
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF EXISTS (
            SELECT 1
            FROM inserted
            WHERE UnitPriceDiscount > 0.30
        )
        BEGIN
            DECLARE @SalesOrderID INT, @ProductID INT, @DiscountPercent DECIMAL(5,2);

            SELECT TOP 1 
                @SalesOrderID = SalesOrderID, 
                @ProductID = ProductID, 
                @DiscountPercent = UnitPriceDiscount * 100
            FROM inserted
            WHERE UnitPriceDiscount > 0.30;

            ROLLBACK TRANSACTION;

            INSERT INTO Audit.DiscountLog (SalesOrderID, ProductID, DiscountPercent, AttemptDate)
            VALUES (@SalesOrderID, @ProductID, @DiscountPercent, GETDATE());

            RAISERROR('Discount cannot exceed 30%% of the unit price. The transaction has been cancelled.', 16, 1);
            RETURN;
        END
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
