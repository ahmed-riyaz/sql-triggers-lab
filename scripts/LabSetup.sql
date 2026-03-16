USE AdventureWorks2022;
GO

CREATE SCHEMA Audit;
GO

CREATE TABLE Audit.DiscountLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    SalesOrderID INT,
    ProductID INT,
    DiscountPercent DECIMAL(5,2),
    AttemptDate DATETIME
);
GO

CREATE TABLE Audit.PriceChangeLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT,
    OldPrice MONEY,
    NewPrice MONEY,
    ChangeDate DATETIME
);
GO

CREATE TABLE Audit.EmployeeDeleteLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeID INT,
    NationalIDNumber NVARCHAR(15),
    JobTitle NVARCHAR(50),
    DeleteDate DATETIME
);
GO

CREATE TABLE Audit.DatabaseChangeLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    EventType NVARCHAR(100),
    ObjectName NVARCHAR(100),
    EventDate DATETIME
);
GO
