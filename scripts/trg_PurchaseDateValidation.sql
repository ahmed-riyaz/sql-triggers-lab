USE AdventureWorks2022;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER trg_PurchaseDateValidation
ON Purchasing.PurchaseOrderHeader
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF EXISTS (
            SELECT 1
            FROM inserted
            WHERE OrderDate > GETDATE()
        )
        BEGIN
            RAISERROR('Order date cannot be later than the current date. The insert has been cancelled.', 16, 1);
            RETURN;
        END

        INSERT INTO Purchasing.PurchaseOrderHeader (
            RevisionNumber, Status, EmployeeID, VendorID, ShipMethodID,
            OrderDate, ShipDate, SubTotal, TaxAmt, Freight
        )
        SELECT
            RevisionNumber, Status, EmployeeID, VendorID, ShipMethodID,
            OrderDate, ShipDate, SubTotal, TaxAmt, Freight
        FROM inserted;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO
