--liquibase formatted sql

--changeset kabinator:005-create-stored-procedures
--comment Create all stored procedures for the database

-- Client Stored Procedures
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

IF OBJECT_ID('dbo.GetClientByPagination', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetClientByPagination
GO
CREATE PROCEDURE dbo.GetClientByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientId',
    @SortDirection NVARCHAR(4) = 'ASC'
AS
BEGIN
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @SQL NVARCHAR(MAX);

    SET @SQL = '
        WITH ClientPaged AS (
            SELECT *, COUNT(*) OVER() AS TotalRecords
            FROM dbo.Client
            WHERE IsActive = 1
        )
        SELECT *
        FROM ClientPaged
        ORDER BY ' + QUOTENAME(@SortColumn) + ' ' + @SortDirection + '
        OFFSET ' + CAST(@Offset AS NVARCHAR) + ' ROWS
        FETCH NEXT ' + CAST(@PageSize AS NVARCHAR) + ' ROWS ONLY';

    EXEC sp_executesql @SQL;
END
GO

-- User Stored Procedures
IF OBJECT_ID('dbo.InsertUser', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertUser
GO
CREATE PROCEDURE dbo.InsertUser
    @UserName NVARCHAR(50),
    @Password NVARCHAR(256),
    @EmailId NVARCHAR(100),
    @ContactNumber NVARCHAR(20),
    @IsActive BIT,
    @CreatedDate DATETIME,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    INSERT INTO [dbo.User] (UserName, [Password], EmailId, ContactNumber, IsActive, CreatedDate, CreatedBy)
    VALUES (@UserName, @Password, @EmailId, @ContactNumber, @IsActive, @CreatedDate, @CreatedBy)
END
GO

IF OBJECT_ID('dbo.UpdateUser', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateUser
GO
CREATE PROCEDURE dbo.UpdateUser
    @UserId INT,
    @UserName NVARCHAR(50),
    @Password NVARCHAR(256),
    @EmailId NVARCHAR(100),
    @ContactNumber NVARCHAR(20),
    @IsActive BIT,
    @UpdatedDate DATETIME,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    UPDATE [dbo.User]
    SET UserName = @UserName,
        [Password] = @Password,
        EmailId = @EmailId,
        ContactNumber = @ContactNumber,
        IsActive = @IsActive,
        UpdatedDate = @UpdatedDate,
        UpdatedBy = @UpdatedBy
    WHERE UserId = @UserId
END
GO

IF OBJECT_ID('dbo.DeleteUser', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteUser
GO
CREATE PROCEDURE dbo.DeleteUser
    @UserId INT
AS
BEGIN
    UPDATE [dbo.User]
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE UserId = @UserId
END
GO

IF OBJECT_ID('dbo.GetUserById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetUserById
GO
CREATE PROCEDURE dbo.GetUserById
    @UserId INT
AS
BEGIN
    SELECT * FROM [dbo.User] WHERE UserId = @UserId AND IsActive = 1
END
GO

IF OBJECT_ID('dbo.GetUsers', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetUsers
GO
CREATE PROCEDURE dbo.GetUsers
AS
BEGIN
    SELECT * FROM [dbo.User] WHERE IsActive = 1
END
GO

-- Role Stored Procedures
IF OBJECT_ID('dbo.InsertRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertRole
GO
CREATE PROCEDURE dbo.InsertRole
    @RoleName NVARCHAR(50),
    @IsActive BIT,
    @CreatedDate DATETIME,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    INSERT INTO dbo.Role (RoleName, IsActive, CreatedDate, CreatedBy)
    VALUES (@RoleName, @IsActive, @CreatedDate, @CreatedBy)
END
GO

IF OBJECT_ID('dbo.UpdateRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateRole
GO
CREATE PROCEDURE dbo.UpdateRole
    @RoleId INT,
    @RoleName NVARCHAR(50),
    @IsActive BIT,
    @UpdatedDate DATETIME,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    UPDATE dbo.Role
    SET RoleName = @RoleName,
        IsActive = @IsActive,
        UpdatedDate = @UpdatedDate,
        UpdatedBy = @UpdatedBy
    WHERE RoleId = @RoleId
END
GO

IF OBJECT_ID('dbo.DeleteRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteRole
GO
CREATE PROCEDURE dbo.DeleteRole
    @RoleId INT
AS
BEGIN
    UPDATE dbo.Role
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE RoleId = @RoleId
END
GO

IF OBJECT_ID('dbo.GetRoleById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetRoleById
GO
CREATE PROCEDURE dbo.GetRoleById
    @RoleId INT
AS
BEGIN
    SELECT * FROM dbo.Role WHERE RoleId = @RoleId AND IsActive = 1
END
GO

-- Permission Stored Procedures
IF OBJECT_ID('dbo.InsertPermission', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertPermission
GO
CREATE PROCEDURE dbo.InsertPermission
    @PermissionName NVARCHAR(100),
    @IsActive BIT,
    @CreatedDate DATETIME,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    INSERT INTO dbo.Permission (PermissionName, IsActive, CreatedDate, CreatedBy)
    VALUES (@PermissionName, @IsActive, @CreatedDate, @CreatedBy)
END
GO

IF OBJECT_ID('dbo.UpdatePermission', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdatePermission
GO
CREATE PROCEDURE dbo.UpdatePermission
    @PermissionId INT,
    @PermissionName NVARCHAR(100),
    @IsActive BIT,
    @UpdatedDate DATETIME,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    UPDATE dbo.Permission
    SET PermissionName = @PermissionName,
        IsActive = @IsActive,
        UpdatedDate = @UpdatedDate,
        UpdatedBy = @UpdatedBy
    WHERE PermissionId = @PermissionId
END
GO

IF OBJECT_ID('dbo.DeletePermission', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeletePermission
GO
CREATE PROCEDURE dbo.DeletePermission
    @PermissionId INT
AS
BEGIN
    UPDATE dbo.Permission
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE PermissionId = @PermissionId
END
GO

IF OBJECT_ID('dbo.GetPermissionById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetPermissionById
GO
CREATE PROCEDURE dbo.GetPermissionById
    @PermissionId INT
AS
BEGIN
    SELECT * FROM dbo.Permission WHERE PermissionId = @PermissionId AND IsActive = 1
END
GO

-- RolePermission Stored Procedures
IF OBJECT_ID('dbo.InsertRolePermission', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertRolePermission
GO
CREATE PROCEDURE dbo.InsertRolePermission
    @RoleId INT,
    @PermissionId INT
AS
BEGIN
    INSERT INTO dbo.RolePermission (RoleId, PermissionId)
    VALUES (@RoleId, @PermissionId)
END
GO

IF OBJECT_ID('dbo.DeleteRolePermission', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteRolePermission
GO
CREATE PROCEDURE dbo.DeleteRolePermission
    @RolePermissionId INT
AS
BEGIN
    UPDATE dbo.RolePermission
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE RolePermissionId = @RolePermissionId
END
GO

IF OBJECT_ID('dbo.DeleteRolePermissionByRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteRolePermissionByRole
GO
CREATE PROCEDURE dbo.DeleteRolePermissionByRole
    @RoleId INT
AS
BEGIN
    UPDATE dbo.RolePermission
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE RoleId = @RoleId
END
GO

-- UserRole Stored Procedures
IF OBJECT_ID('dbo.InsertUserRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.InsertUserRole
GO
CREATE PROCEDURE dbo.InsertUserRole
    @UserId INT,
    @RoleId INT
AS
BEGIN
    INSERT INTO dbo.UserRole (UserId, RoleId)
    VALUES (@UserId, @RoleId)
END
GO

IF OBJECT_ID('dbo.DeleteUserRole', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteUserRole
GO
CREATE PROCEDURE dbo.DeleteUserRole
    @UserRoleId INT
AS
BEGIN
    UPDATE dbo.UserRole
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE UserRoleId = @UserRoleId
END
GO

IF OBJECT_ID('dbo.DeleteUserRoleByUser', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteUserRoleByUser
GO
CREATE PROCEDURE dbo.DeleteUserRoleByUser
    @UserId INT
AS
BEGIN
    UPDATE dbo.UserRole
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE UserId = @UserId
END
GO

-- Batch Stored Procedures
CREATE PROCEDURE dbo.GetBatch
    @BatchId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchId IS NULL
        SELECT * FROM dbo.Batch;
    ELSE
        SELECT * FROM dbo.Batch WHERE BatchId = @BatchId;
END
GO

CREATE PROCEDURE dbo.InsertBatch
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Batch (BatchName)
    VALUES (@BatchName);
END
GO

CREATE PROCEDURE dbo.UpdateBatch
    @BatchId INT,
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Batch
    SET BatchName = @BatchName
    WHERE BatchId = @BatchId;
END
GO

CREATE PROCEDURE dbo.DeleteBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.Batch WHERE BatchId = @BatchId;
END
GO

-- BatchDetails Stored Procedures
CREATE PROCEDURE dbo.GetBatchDetails
    @BatchDetailId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchDetailId IS NULL
        SELECT * FROM dbo.BatchDetails;
    ELSE
        SELECT * FROM dbo.BatchDetails WHERE BatchDetailId = @BatchDetailId;
END
GO

CREATE PROCEDURE dbo.InsertBatchDetails
    @BatchId INT,
    @Year INT,
    @Month INT,
    @Name NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BatchDetails (BatchId, Year, Month, Name)
    VALUES (@BatchId, @Year, @Month, @Name);
END
GO

CREATE PROCEDURE dbo.UpdateBatchDetails
    @BatchDetailId INT,
    @BatchId INT,
    @Year INT,
    @Month INT,
    @Name NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.BatchDetails
    SET BatchId = @BatchId,
        Year = @Year,
        Month = @Month,
        Name = @Name
    WHERE BatchDetailId = @BatchDetailId;
END
GO

CREATE PROCEDURE dbo.DeleteBatchDetails
    @BatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.BatchDetails WHERE BatchDetailId = @BatchDetailId;
END
GO

-- SubBatchDetails Stored Procedures
CREATE PROCEDURE dbo.GetSubBatchDetails
    @SubBatchDetailId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @SubBatchDetailId IS NULL
        SELECT * FROM dbo.SubBatchDetails;
    ELSE
        SELECT * FROM dbo.SubBatchDetails WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO

CREATE PROCEDURE dbo.InsertSubBatchDetails
    @BatchDetailId INT,
    @BatchStatusId INT,
    @NoOfFD INT,
    @Amount DECIMAL(18,2),
    @VPPAmount DECIMAL(18,2),
    @NCLTAmount DECIMAL(18,2),
    @ErrorDetails NVARCHAR(MAX),
    @Comments NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.SubBatchDetails
        (BatchDetailId, BatchStatusId, NoOfFD, Amount, VPPAmount, NCLTAmount, ErrorDetails, Comments)
    VALUES
        (@BatchDetailId, @BatchStatusId, @NoOfFD, @Amount, @VPPAmount, @NCLTAmount, @ErrorDetails, @Comments);
END
GO

CREATE PROCEDURE dbo.UpdateSubBatchDetails
    @SubBatchDetailId INT,
    @BatchDetailId INT,
    @BatchStatusId INT,
    @NoOfFD INT,
    @Amount DECIMAL(18,2),
    @VPPAmount DECIMAL(18,2),
    @NCLTAmount DECIMAL(18,2),
    @ErrorDetails NVARCHAR(MAX),
    @Comments NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.SubBatchDetails
    SET BatchDetailId = @BatchDetailId,
        BatchStatusId = @BatchStatusId,
        NoOfFD = @NoOfFD,
        Amount = @Amount,
        VPPAmount = @VPPAmount,
        NCLTAmount = @NCLTAmount,
        ErrorDetails = @ErrorDetails,
        Comments = @Comments
    WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO

CREATE PROCEDURE dbo.DeleteSubBatchDetails
    @SubBatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.SubBatchDetails WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO

-- BatchStatus Stored Procedures
CREATE PROCEDURE dbo.GetBatchStatus
    @BatchStatusId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchStatusId IS NULL
        SELECT * FROM dbo.BatchStatus;
    ELSE
        SELECT * FROM dbo.BatchStatus WHERE BatchStatusId = @BatchStatusId;
END
GO

CREATE PROCEDURE dbo.InsertBatchStatus
    @StatusName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BatchStatus (StatusName)
    VALUES (@StatusName);
END
GO

CREATE PROCEDURE dbo.UpdateBatchStatus
    @BatchStatusId INT,
    @StatusName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.BatchStatus
    SET StatusName = @StatusName,
        ModifiedDate = GETDATE()
    WHERE BatchStatusId = @BatchStatusId;
END
GO

CREATE PROCEDURE dbo.DeleteBatchStatus
    @BatchStatusId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.BatchStatus
    WHERE BatchStatusId = @BatchStatusId;
END
GO
