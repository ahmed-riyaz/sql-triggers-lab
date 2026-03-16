USE AdventureWorks2022;
GO

SET QUOTED_IDENTIFIER ON;
GO

DELETE FROM Audit.DiscountLog;
DELETE FROM Audit.PriceChangeLog;
DELETE FROM Audit.EmployeeDeleteLog;
DELETE FROM Audit.DatabaseChangeLog;
GO

PRINT '============================================';
PRINT 'TEST 1: Verify Audit Schema and Tables';
PRINT '============================================';

SELECT TABLE_SCHEMA, TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'Audit';
GO

PRINT '';
PRINT '============================================';
PRINT 'TEST 2: Discount Validation Trigger';
PRINT 'Attempting to insert with 50% discount (should fail)';
PRINT '============================================';

BEGIN TRY
    INSERT INTO Sales.SalesOrderDetail 
        (SalesOrderID, CarrierTrackingNumber, OrderQty, ProductID, SpecialOfferID, UnitPrice, UnitPriceDiscount, ModifiedDate)
    VALUES 
        (43659, NULL, 1, 776, 1, 2024.994, 0.50, GETDATE());
END TRY
BEGIN CATCH
    PRINT 'ERROR CAUGHT: ' + ERROR_MESSAGE();
END CATCH
GO

PRINT '';
PRINT 'Discount Log Contents:';
SELECT * FROM Audit.DiscountLog;
GO

PRINT '';
PRINT '============================================';
PRINT 'TEST 3: Purchase Date Validation Trigger';
PRINT 'Attempting to insert a future-dated order (should fail)';
PRINT '============================================';

BEGIN TRY
    INSERT INTO Purchasing.PurchaseOrderHeader
        (RevisionNumber, Status, EmployeeID, VendorID, ShipMethodID, OrderDate, ShipDate, SubTotal, TaxAmt, Freight)
    VALUES
        (0, 1, 258, 1492, 1, '2030-01-01', '2030-02-01', 100.00, 8.00, 5.00);
END TRY
BEGIN CATCH
    PRINT 'ERROR CAUGHT: ' + ERROR_MESSAGE();
END CATCH
GO

PRINT '';
PRINT '============================================';
PRINT 'TEST 4: Product Price Audit Trigger';
PRINT 'Updating price for ProductID 680';
PRINT '============================================';

PRINT 'Before Update:';
SELECT ProductID, Name, ListPrice FROM Production.Product WHERE ProductID = 680;

UPDATE Production.Product SET ListPrice = 999.99 WHERE ProductID = 680;

PRINT '';
PRINT 'After Update:';
SELECT ProductID, Name, ListPrice FROM Production.Product WHERE ProductID = 680;

PRINT '';
PRINT 'Price Change Log:';
SELECT * FROM Audit.PriceChangeLog;
GO

UPDATE Production.Product SET ListPrice = 1431.50 WHERE ProductID = 680;
GO

PRINT '';
PRINT '============================================';
PRINT 'TEST 5: Database Monitoring DDL Trigger';
PRINT 'Creating and dropping a test table';
PRINT '============================================';

IF OBJECT_ID('dbo.TestTriggerTable', 'U') IS NOT NULL
    DROP TABLE dbo.TestTriggerTable;
GO

CREATE TABLE dbo.TestTriggerTable (ID INT);
GO

ALTER TABLE dbo.TestTriggerTable ADD TestColumn VARCHAR(50);
GO

DROP TABLE dbo.TestTriggerTable;
GO

PRINT 'Database Change Log:';
SELECT * FROM Audit.DatabaseChangeLog;
GO

PRINT '';
PRINT '============================================';
PRINT 'TEST 6: Verify All Triggers Exist';
PRINT '============================================';

SELECT name AS TriggerName, 
       OBJECT_NAME(parent_id) AS TableName, 
       type_desc AS TriggerType,
       is_disabled AS IsDisabled
FROM sys.triggers
WHERE name IN ('trg_DiscountValidation', 'trg_PurchaseDateValidation', 
               'trg_ProductPriceAudit', 'trg_EmployeeDeleteAudit', 'trg_DatabaseMonitoring');
GO
