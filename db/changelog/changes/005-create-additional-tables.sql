--liquibase formatted sql

--changeset account:005-create-additional-tables
--comment Create Configuration, FileOperation, ClientPaymentStatus, and SubBatchClientMapping tables

-- Create Configuration table
CREATE TABLE dbo.Configuration (
    ConfigurationId INT IDENTITY(1,1) PRIMARY KEY,
    ConfigKey NVARCHAR(100) NOT NULL UNIQUE,
    ConfigValue NVARCHAR(MAX) NULL,
    Description NVARCHAR(500) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL
);

-- Create FileOperationStatus table first (referenced by FileOperation)
CREATE TABLE dbo.FileOperationStatus (
    FileOperationStatusId INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(200) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL
);

-- Create FileOperation table
CREATE TABLE dbo.FileOperation (
    FileOperationId INT IDENTITY(1,1) PRIMARY KEY,
    OperationName NVARCHAR(100) NOT NULL,
    FileName NVARCHAR(255) NULL,
    FilePath NVARCHAR(500) NULL,
    FileSize BIGINT NULL,
    FileOperationStatusId INT NOT NULL,
    ProcessedRecords INT NULL,
    TotalRecords INT NULL,
    ErrorMessage NVARCHAR(MAX) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL,
    CONSTRAINT FK_FileOperation_FileOperationStatus FOREIGN KEY (FileOperationStatusId) REFERENCES dbo.FileOperationStatus(FileOperationStatusId)
);

-- Create ClientPaymentStatus table
CREATE TABLE dbo.ClientPaymentStatus (
    ClientPaymentStatusId INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(200) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL
);

-- Create SubBatchClientMapping table
CREATE TABLE dbo.SubBatchClientMapping (
    SubBatchClientMappingId INT IDENTITY(1,1) PRIMARY KEY,
    SubBatchDetailsId INT NOT NULL,
    ClientId INT NOT NULL,
    Status INT NULL,
    Amount DECIMAL(18,2) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL,
    CONSTRAINT FK_SubBatchClientMapping_SubBatchDetails FOREIGN KEY (SubBatchDetailsId) REFERENCES dbo.SubBatchDetails(SubBatchDetailsId),
    CONSTRAINT FK_SubBatchClientMapping_Client FOREIGN KEY (ClientId) REFERENCES dbo.Client(ClientId),
    CONSTRAINT FK_SubBatchClientMapping_Status FOREIGN KEY (Status) REFERENCES dbo.ClientPaymentStatus(ClientPaymentStatusId)
);

-- Create Master tables
CREATE TABLE dbo.Master$ (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    -- Add columns based on actual master data structure
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

CREATE TABLE dbo.MasterData_02082025 (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    -- Add columns based on actual master data structure
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

-- Create indexes for better performance
CREATE INDEX IX_Configuration_ConfigKey ON dbo.Configuration(ConfigKey);
CREATE INDEX IX_FileOperation_FileOperationStatusId ON dbo.FileOperation(FileOperationStatusId);
CREATE INDEX IX_FileOperation_CreatedDate ON dbo.FileOperation(CreatedDate);
CREATE INDEX IX_SubBatchClientMapping_SubBatchDetailsId ON dbo.SubBatchClientMapping(SubBatchDetailsId);
CREATE INDEX IX_SubBatchClientMapping_ClientId ON dbo.SubBatchClientMapping(ClientId);
CREATE INDEX IX_SubBatchClientMapping_Status ON dbo.SubBatchClientMapping(Status);
