--liquibase formatted sql

--changeset account:001-create-batch-tables
--comment Create Batch and BatchStatus tables for the Account database

-- Create BatchStatus table first (referenced by Batch)
CREATE TABLE dbo.BatchStatus (
    BatchStatusId INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(200) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL
);

-- Create Batch table
CREATE TABLE dbo.Batch (
    BatchId INT IDENTITY(1,1) PRIMARY KEY,
    BatchName NVARCHAR(100) NOT NULL,
    BatchDescription NVARCHAR(500) NULL,
    BatchStatusId INT NOT NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL,
    CONSTRAINT FK_Batch_BatchStatus FOREIGN KEY (BatchStatusId) REFERENCES dbo.BatchStatus(BatchStatusId)
);

-- Create indexes for better performance
CREATE INDEX IX_Batch_BatchStatusId ON dbo.Batch(BatchStatusId);
CREATE INDEX IX_Batch_CreatedDate ON dbo.Batch(CreatedDate);
CREATE INDEX IX_BatchStatus_StatusName ON dbo.BatchStatus(StatusName);
