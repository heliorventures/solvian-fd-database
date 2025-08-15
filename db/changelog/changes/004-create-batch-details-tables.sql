--liquibase formatted sql

--changeset kabinator:004-create-batch-details-tables
--comment Create BatchDetails and SubBatchDetails tables

-- Create BatchDetails table
CREATE TABLE dbo.BatchDetails (
    BatchDetailId INT IDENTITY(1,1) PRIMARY KEY,
    BatchId INT NOT NULL,
    Year INT NOT NULL,
    Month INT NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);

-- Create SubBatchDetails table
CREATE TABLE dbo.SubBatchDetails (
    SubBatchDetailId INT IDENTITY(1,1) PRIMARY KEY,
    BatchDetailId INT NOT NULL,
    BatchStatusId INT NOT NULL,
    NoOfFD INT NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    VPPAmount DECIMAL(18,2) NOT NULL,
    NCLTAmount DECIMAL(18,2) NOT NULL,
    ErrorDetails NVARCHAR(MAX) NULL,
    Comments NVARCHAR(MAX) NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);

-- Add foreign key constraints
ALTER TABLE dbo.BatchDetails
ADD CONSTRAINT FK_BatchDetails_Batch 
FOREIGN KEY (BatchId) REFERENCES dbo.Batch(BatchId);

ALTER TABLE dbo.SubBatchDetails
ADD CONSTRAINT FK_SubBatchDetails_BatchDetails 
FOREIGN KEY (BatchDetailId) REFERENCES dbo.BatchDetails(BatchDetailId);

ALTER TABLE dbo.SubBatchDetails
ADD CONSTRAINT FK_SubBatchDetails_BatchStatus 
FOREIGN KEY (BatchStatusId) REFERENCES dbo.BatchStatus(BatchStatusId);

--changeset kabinator:004-update-subbatchdetails-table
--comment Update SubBatchDetails table with new columns and nullable constraints

-- Add new columns
ALTER TABLE dbo.SubBatchDetails
ADD SubBatchName NVARCHAR(200) NOT NULL DEFAULT '';

ALTER TABLE dbo.SubBatchDetails
ADD BankType NVARCHAR(100) NULL;

-- Make existing columns nullable
ALTER TABLE dbo.SubBatchDetails
ALTER COLUMN NoOfFD INT NULL;

ALTER TABLE dbo.SubBatchDetails
ALTER COLUMN Amount DECIMAL(18,2) NULL;

ALTER TABLE dbo.SubBatchDetails
ALTER COLUMN VPPAmount DECIMAL(18,2) NULL;

ALTER TABLE dbo.SubBatchDetails
ALTER COLUMN NCLTAmount DECIMAL(18,2) NULL;

-- Remove the default constraint after data migration
-- Note: This should be done after ensuring all existing rows have proper SubBatchName values
-- ALTER TABLE dbo.SubBatchDetails
-- ALTER COLUMN SubBatchName NVARCHAR(200) NOT NULL;
