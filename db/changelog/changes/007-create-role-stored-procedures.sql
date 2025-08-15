--liquibase formatted sql

--changeset kabinator:007-create-role-stored-procedures
--comment Create Role stored procedures

-- InsertRole Stored Procedure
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

-- UpdateRole Stored Procedure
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

-- DeleteRole Stored Procedure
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

-- GetRoleById Stored Procedure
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
