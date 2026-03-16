USE AdventureWorks2022;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER TRIGGER trg_EmployeeDeleteAudit
ON HumanResources.Employee
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        INSERT INTO Audit.EmployeeDeleteLog (EmployeeID, NationalIDNumber, JobTitle, DeleteDate)
        SELECT BusinessEntityID, NationalIDNumber, JobTitle, GETDATE()
        FROM deleted;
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
