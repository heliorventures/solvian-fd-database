--liquibase formatted sql

--changeset kabinator:005-create-client-stored-procedures
--comment Create Client stored procedures

-- InsertClient Stored Procedure
IF OBJECT_ID('dbo.InsertClient', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertClient
GO
CREATE PROCEDURE dbo.InsertClient
    @ClientName NVARCHAR(255),
    @FDDate DATE,
    @FDNumber NVARCHAR(50),    
    @CompanyName NVARCHAR(255),
    @FDAmount DECIMAL(18,2),
    @AmountPaid DECIMAL(18,2),
    @OwnershipPer INT,
    @VPPPaid DECIMAL(18,2),
    @NCLTPaid DECIMAL(18,2),
    @Tenure INT,
    @IsNCLT BIT,
    @BankName NVARCHAR(255),
    @BankBranch NVARCHAR(100),
    @AccountNumber NVARCHAR(50),
    @IFSCCode NVARCHAR(20),
    @TallyEntry NVARCHAR(250) = NULL,
    @Previous_FDNumber NVARCHAR(50) = NULL,
    @ContactNumber NVARCHAR(20) = NULL,
    @Stat NVARCHAR(50) = NULL,
    @RemitterAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryName NVARCHAR(100) = NULL,
    @Address NVARCHAR(255) = NULL,
    @CreatedBy NVARCHAR(50),
    @IsActive BIT, 
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Client
    (
        ClientName, FDDate, FDNumber, CompanyName, FDAmount, AmountPaid, OwnershipPer,
        VPPPaid, NCLTPaid, Tenure, IsNCLT, BankName, BankBranch, AccountNumber, IFSCCode,
        TallyEntry, Previous_FDNumber, ContactNumber, Stat, RemitterAccountNo,
        BeneficiaryAccountNo, BeneficiaryName, Address, CreatedDate, CreatedBy, IsActive, BatchId
    )
    VALUES
    (
        @ClientName, @FDDate, @FDNumber, @CompanyName, @FDAmount, @AmountPaid, @OwnershipPer,
        @VPPPaid, @NCLTPaid, @Tenure, @IsNCLT, @BankName, @BankBranch, @AccountNumber, @IFSCCode,
        @TallyEntry, @Previous_FDNumber, @ContactNumber, @Stat, @RemitterAccountNo,
        @BeneficiaryAccountNo, @BeneficiaryName, @Address, GETDATE(), @CreatedBy, @IsActive, @BatchId
    );
END
GO

-- UpdateClient Stored Procedure
IF OBJECT_ID('dbo.UpdateClient', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateClient
GO
CREATE PROCEDURE dbo.UpdateClient
    @ClientId INT,
    @ClientName NVARCHAR(255),
    @FDDate DATE,
    @FDNumber NVARCHAR(50),    
    @CompanyName NVARCHAR(255),
    @FDAmount DECIMAL(18,2),
    @AmountPaid DECIMAL(18,2),
    @OwnershipPer INT,
    @VPPPaid DECIMAL(18,2),
    @NCLTPaid DECIMAL(18,2),
    @Tenure INT,
    @IsNCLT BIT,
    @BankName NVARCHAR(255),
    @BankBranch NVARCHAR(100),
    @AccountNumber NVARCHAR(50),
    @IFSCCode NVARCHAR(20),
    @TallyEntry NVARCHAR(250) = NULL,
    @Previous_FDNumber NVARCHAR(50) = NULL,
    @ContactNumber NVARCHAR(20) = NULL,
    @Stat NVARCHAR(50) = NULL,
    @RemitterAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryName NVARCHAR(100) = NULL,
    @Address NVARCHAR(255) = NULL,
    @UpdatedBy NVARCHAR(50),
    @IsActive BIT,
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Client
    SET
        ClientName = @ClientName,
        FDDate = @FDDate,
        FDNumber = @FDNumber,
        CompanyName = @CompanyName,
        FDAmount = @FDAmount,
        AmountPaid = @AmountPaid,
        OwnershipPer = @OwnershipPer,
        VPPPaid = @VPPPaid,
        NCLTPaid = @NCLTPaid,
        Tenure = @Tenure,
        IsNCLT = @IsNCLT,
        BankName = @BankName,
        BankBranch = @BankBranch,
        AccountNumber = @AccountNumber,
        IFSCCode = @IFSCCode,
        TallyEntry = @TallyEntry,
        Previous_FDNumber = @Previous_FDNumber,
        ContactNumber = @ContactNumber,
        Stat = @Stat,
        RemitterAccountNo = @RemitterAccountNo,
        BeneficiaryAccountNo = @BeneficiaryAccountNo,
        BeneficiaryName = @BeneficiaryName,
        Address = @Address,
        UpdatedDate = GETDATE(),
        UpdatedBy = @UpdatedBy,
        IsActive = @IsActive,
        BatchId = @BatchId
    WHERE ClientId = @ClientId;
END
GO

-- DeleteClient Stored Procedure
IF OBJECT_ID('dbo.DeleteClient', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteClient
GO
CREATE PROCEDURE dbo.DeleteClient
    @ClientId INT
AS
BEGIN
    UPDATE dbo.Client
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE ClientId = @ClientId
END
GO

-- GetClientByClientId Stored Procedure
IF OBJECT_ID('dbo.GetClientByClientId', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetClientByClientId
GO
CREATE PROCEDURE dbo.GetClientByClientId
    @ClientId INT
AS
BEGIN
    SELECT *
    FROM dbo.Client
    WHERE ClientId = @ClientId AND IsActive = 1
END
GO

-- GetClientByPagination Stored Procedure
IF OBJECT_ID('dbo.GetClientByPagination', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetClientByPagination
GO
CREATE PROCEDURE dbo.GetClientByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientId',
    @SortDirection NVARCHAR(4) = 'ASC',
    @ClientName VARCHAR(255) = NULL,
    @BatchId INT = NULL,
    @FDNumber NVARCHAR(50) = NULL
AS
BEGIN
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = N'
        WITH ClientPaged AS (
            SELECT *, COUNT(*) OVER() AS TotalRecords
            FROM dbo.Client
            WHERE IsActive = 1
              AND (@ClientName IS NULL OR ClientName LIKE ''%'' + @ClientName + ''%'')
              AND (@BatchId IS NULL OR BatchId = @BatchId)
              AND (@FDNumber IS NULL OR FDNumber = @FDNumber)
        )
        SELECT *
        FROM ClientPaged
        ORDER BY ' + QUOTENAME(@SortColumn) + ' ' + @SortDirection + '
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY';

    EXEC sp_executesql 
        @SQL,
        N'@ClientName VARCHAR(255), @BatchId INT, @FDNumber NVARCHAR(50), @Offset INT, @PageSize INT',
        @ClientName, @BatchId, @FDNumber, @Offset, @PageSize;
END
GO
