--liquibase formatted sql

--changeset account:004-create-batch-details-tables
--comment Create BatchDetails and SubBatchDetails tables

-- Create BatchDetails table
CREATE TABLE dbo.BatchDetails (
    BatchDetailId INT IDENTITY(1,1) PRIMARY KEY,
    BatchId INT NOT NULL,
    Year INT NULL,
    Month INT NULL,
    Name NVARCHAR(100) NOT NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_BatchDetails_Batch FOREIGN KEY (BatchId) REFERENCES dbo.Batch(BatchId)
);

-- Create SubBatchDetails table
CREATE TABLE dbo.SubBatchDetails (
    SubBatchDetailId INT IDENTITY(1,1) PRIMARY KEY,
    SubBatchName NVARCHAR(100) NOT NULL,
    BatchDetailId INT NOT NULL,
    BatchStatusId INT NOT NULL,
    NoOfFD INT NULL,
    Amount DECIMAL(18,2) NULL,
    VPPAmount DECIMAL(18,2) NULL,
    NCLTAmount DECIMAL(18,2) NULL,
    BankType NVARCHAR(50) NULL,
    ErrorDetails NVARCHAR(MAX) NULL,
    Comments NVARCHAR(MAX) NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_SubBatchDetails_BatchDetails FOREIGN KEY (BatchDetailId) REFERENCES dbo.BatchDetails(BatchDetailId),
    CONSTRAINT FK_SubBatchDetails_BatchStatus FOREIGN KEY (BatchStatusId) REFERENCES dbo.BatchStatus(BatchStatusId)
);

-- Create indexes for better performance
CREATE INDEX IX_BatchDetails_BatchId ON dbo.BatchDetails(BatchId);
CREATE INDEX IX_SubBatchDetails_BatchDetailsId ON dbo.SubBatchDetails(BatchDetailsId);
CREATE INDEX IX_SubBatchDetails_Status ON dbo.SubBatchDetails(Status);
