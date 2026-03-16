# SQL Server Triggers Lab

**Student Name:** Riyasdeen Abdul Hakkim  
**Student Number:** n01708860  
**Lab Title:** Introduction to SQL Server Triggers and Business Rule Enforcement  
**Database:** AdventureWorks2022

## Project Structure

```
/scripts        - All SQL trigger and setup scripts
/report         - Lab report (PDF)
/screenshots    - Execution result screenshots
```

## Scripts

| File | Description |
|------|-------------|
| LabSetup.sql | Creates the Audit schema and all audit logging tables |
| trg_DiscountValidation.sql | AFTER INSERT/UPDATE trigger preventing discounts over 30% |
| trg_PurchaseDateValidation.sql | INSTEAD OF INSERT trigger blocking future-dated purchase orders |
| trg_ProductPriceAudit.sql | AFTER UPDATE trigger logging product price changes |
| trg_EmployeeDeleteAudit.sql | AFTER DELETE trigger archiving deleted employee records |
| trg_DatabaseMonitoring.sql | DDL trigger monitoring table drops and alterations |

## How to Run

1. Open SQL Server Management Studio
2. Connect to your SQL Server instance with AdventureWorks2022 installed
3. Run LabSetup.sql first to create the Audit schema and tables
4. Run each trigger script to create the triggers
5. Test each trigger using the test statements provided in the report
