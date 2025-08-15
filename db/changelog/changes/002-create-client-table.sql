--liquibase formatted sql

--changeset kabinator:002-create-client-table
--comment Create Client table with all columns and foreign key to Batch

-- Create Client table
CREATE TABLE dbo.Client (
    ClientId INT IDENTITY(1,1) PRIMARY KEY,
    ClientName NVARCHAR(255) NULL,
    FDDate DATE NULL,
    FDNumber NVARCHAR(50) NULL,
    CompanyName NVARCHAR(255) NULL,
    FDAmount DECIMAL(18,2) NULL,
    AmountPaid DECIMAL(18,2) NULL,
    OwnershipPer INT NULL,
    VPPPaid DECIMAL(18,2) NULL,
    NCLTPaid DECIMAL(18,2) NULL,
    Tenure INT NULL,
    IsNCLT BIT NULL,
    BankName NVARCHAR(255) NULL,
    BankBranch NVARCHAR(100) NULL,
    AccountNumber NVARCHAR(50) NULL,
    IFSCCode NVARCHAR(20) NULL,
    TallyEntry NVARCHAR(250) NULL,
    Previous_FDNumber NVARCHAR(50) NULL,
    ContactNumber NVARCHAR(20) NULL,
    Stat NVARCHAR(50) NULL,
    RemitterAccountNo NVARCHAR(50) NULL,
    BeneficiaryAccountNo NVARCHAR(50) NULL,
    BeneficiaryName NVARCHAR(100) NULL,
    Address NVARCHAR(255) NULL,
    CreatedDate DATETIME NULL,
    CreatedBy NVARCHAR(50) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL,
    IsActive BIT NULL,
    BatchId INT NOT NULL DEFAULT 1
);

-- Add foreign key constraint
ALTER TABLE dbo.Client
ADD CONSTRAINT FK_Client_Batch 
FOREIGN KEY (BatchId) REFERENCES dbo.Batch(BatchId);
