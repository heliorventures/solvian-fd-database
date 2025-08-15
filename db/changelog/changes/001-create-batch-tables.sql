--liquibase formatted sql

--changeset kabinator:001-create-batch-tables
--comment Create Batch and BatchStatus tables

-- Create Batch table
CREATE TABLE dbo.Batch (
    BatchId INT IDENTITY(1,1) PRIMARY KEY,
    BatchName NVARCHAR(100) NOT NULL UNIQUE,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);

-- Create BatchStatus table
CREATE TABLE dbo.BatchStatus (
    BatchStatusId INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    ModifiedDate DATETIME NULL
);

-- Insert initial batches
INSERT INTO dbo.Batch (BatchName)
VALUES ('Batch 1'), ('Batch 2'), ('Batch 3');
