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
