--liquibase formatted sql

--changeset kabinator:020-add-columns-to-client-table
--comment Add FamilyCode, City, NetPayable, and AdocPaid columns to Client table

-- Add FamilyCode column
ALTER TABLE dbo.Client
ADD FamilyCode NVARCHAR(50) NULL;

-- Add City column
ALTER TABLE dbo.Client
ADD City NVARCHAR(100) NULL;

-- Add NetPayable column
ALTER TABLE dbo.Client
ADD NetPayable DECIMAL(18,2) NULL;

-- Add AdocPaid column
ALTER TABLE dbo.Client
ADD AdocPaid DECIMAL(18,2) NULL;
