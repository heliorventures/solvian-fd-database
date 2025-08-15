--liquibase formatted sql

--changeset kabinator:009-create-rolepermission-stored-procedures
--comment Create RolePermission stored procedures

-- InsertRolePermission Stored Procedure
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

-- DeleteRolePermission Stored Procedure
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

-- DeleteRolePermissionByRole Stored Procedure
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
