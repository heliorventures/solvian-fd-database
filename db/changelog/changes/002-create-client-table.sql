--liquibase formatted sql

--changeset account:002-create-client-table
--comment Create Client table for the Account database

CREATE TABLE dbo.Client (
    ClientId INT IDENTITY(1,1) PRIMARY KEY,
    ClientCode NVARCHAR(20) NOT NULL UNIQUE,
    ClientName NVARCHAR(100) NOT NULL,
    ContactPerson NVARCHAR(100) NULL,
    Email NVARCHAR(100) NULL,
    Phone NVARCHAR(20) NULL,
    AltContactNumber NVARCHAR(20) NULL,
    Address NVARCHAR(500) NULL,
    City NVARCHAR(50) NULL,
    State NVARCHAR(50) NULL,
    PostalCode NVARCHAR(20) NULL,
    Country NVARCHAR(50) NULL,
    FamilyCode NVARCHAR(20) NULL,
    NetPayable DECIMAL(18,2) NULL,
    AdocPaid DECIMAL(18,2) NULL,
    NominiName NVARCHAR(100) NULL,
    Comment NVARCHAR(1000) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    ModifiedDate DATETIME2 NULL,
    ModifiedBy NVARCHAR(50) NULL
);

-- Create indexes for better performance
CREATE INDEX IX_Client_ClientCode ON dbo.Client(ClientCode);
CREATE INDEX IX_Client_ClientName ON dbo.Client(ClientName);
CREATE INDEX IX_Client_Email ON dbo.Client(Email);
CREATE INDEX IX_Client_FamilyCode ON dbo.Client(FamilyCode);
CREATE INDEX IX_Client_IsActive ON dbo.Client(IsActive);
