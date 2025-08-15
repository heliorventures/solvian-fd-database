--liquibase formatted sql

--changeset kabinator:010-create-userrole-stored-procedures
--comment Create UserRole stored procedures

-- InsertUserRole Stored Procedure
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

-- DeleteUserRole Stored Procedure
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

-- DeleteUserRoleByUser Stored Procedure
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
