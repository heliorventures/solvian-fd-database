--liquibase formatted sql

--changeset kabinator:008-create-permission-stored-procedures
--comment Create Permission stored procedures

-- InsertPermission Stored Procedure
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

-- UpdatePermission Stored Procedure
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

-- DeletePermission Stored Procedure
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

-- GetPermissionById Stored Procedure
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
