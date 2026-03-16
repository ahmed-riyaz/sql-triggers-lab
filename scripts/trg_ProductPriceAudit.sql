USE AdventureWorks2022;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER trg_ProductPriceAudit
ON Production.Product
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF UPDATE(ListPrice)
        BEGIN
            INSERT INTO Audit.PriceChangeLog (ProductID, OldPrice, NewPrice, ChangeDate)
            SELECT d.ProductID, d.ListPrice, i.ListPrice, GETDATE()
            FROM deleted d
            INNER JOIN inserted i ON d.ProductID = i.ProductID
            WHERE d.ListPrice <> i.ListPrice;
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
