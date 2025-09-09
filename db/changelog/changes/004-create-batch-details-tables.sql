--liquibase formatted sql

--changeset account:004-create-batch-details-tables
--comment Create BatchDetails and SubBatchDetails tables

-- Create BatchDetails table
CREATE TABLE dbo.BatchDetails (
    BatchDetailsId INT IDENTITY(1,1) PRIMARY KEY,
    BatchId INT NOT NULL,
    DetailsName NVARCHAR(100) NOT NULL,
    DetailsDescription NVARCHAR(500) NULL,
    Amount DECIMAL(18,2) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL,
    CONSTRAINT FK_BatchDetails_Batch FOREIGN KEY (BatchId) REFERENCES dbo.Batch(BatchId)
);

-- Create SubBatchDetails table
CREATE TABLE dbo.SubBatchDetails (
    SubBatchDetailsId INT IDENTITY(1,1) PRIMARY KEY,
    BatchDetailsId INT NOT NULL,
    SubBatchName NVARCHAR(100) NOT NULL,
    SubBatchDescription NVARCHAR(500) NULL,
    Amount DECIMAL(18,2) NULL,
    Status NVARCHAR(50) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL,
    CONSTRAINT FK_SubBatchDetails_BatchDetails FOREIGN KEY (BatchDetailsId) REFERENCES dbo.BatchDetails(BatchDetailsId)
);

-- Create indexes for better performance
CREATE INDEX IX_BatchDetails_BatchId ON dbo.BatchDetails(BatchId);
CREATE INDEX IX_SubBatchDetails_BatchDetailsId ON dbo.SubBatchDetails(BatchDetailsId);
CREATE INDEX IX_SubBatchDetails_Status ON dbo.SubBatchDetails(Status);
