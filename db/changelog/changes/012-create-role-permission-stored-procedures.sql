--liquibase formatted sql

--changeset account:012-create-role-permission-stored-procedures
--comment Create Role and Permission stored procedures for CRUD operations

-- Insert Role stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertRole
    @RoleName NVARCHAR(50),
    @RoleDescription NVARCHAR(200) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Role (
            RoleName, RoleDescription, CreatedBy
        )
        VALUES (
            @RoleName, @RoleDescription, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS RoleId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Role stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateRole
    @RoleId INT,
    @RoleName NVARCHAR(50),
    @RoleDescription NVARCHAR(200) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Role SET
            RoleName = @RoleName,
            RoleDescription = @RoleDescription,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE RoleId = @RoleId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get Role by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetRoleById
    @RoleId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        RoleId, RoleName, RoleDescription, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Role
    WHERE RoleId = @RoleId AND IsActive = 1;
END;

-- Get all Roles stored procedure
CREATE OR ALTER PROCEDURE dbo.GetRoles
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        RoleId, RoleName, RoleDescription, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Role
    WHERE IsActive = 1
    ORDER BY RoleName;
END;

-- Delete Role stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteRole
    @RoleId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Role SET
            IsActive = 0,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE RoleId = @RoleId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Insert Permission stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertPermission
    @PermissionName NVARCHAR(100),
    @PermissionDescription NVARCHAR(200) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Permission (
            PermissionName, PermissionDescription, CreatedBy
        )
        VALUES (
            @PermissionName, @PermissionDescription, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS PermissionId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Permission stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdatePermission
    @PermissionId INT,
    @PermissionName NVARCHAR(100),
    @PermissionDescription NVARCHAR(200) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Permission SET
            PermissionName = @PermissionName,
            PermissionDescription = @PermissionDescription,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE PermissionId = @PermissionId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get Permission by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetPermissionById
    @PermissionId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        PermissionId, PermissionName, PermissionDescription, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Permission
    WHERE PermissionId = @PermissionId AND IsActive = 1;
END;

-- Get all Permissions stored procedure
CREATE OR ALTER PROCEDURE dbo.GetPermissions
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        PermissionId, PermissionName, PermissionDescription, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Permission
    WHERE IsActive = 1
    ORDER BY PermissionName;
END;

-- Delete Permission stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeletePermission
    @PermissionId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Permission SET
            IsActive = 0,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE PermissionId = @PermissionId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Insert RolePermission stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertRolePermission
    @RoleId INT,
    @PermissionId INT,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.RolePermission (
            RoleId, PermissionId, CreatedBy
        )
        VALUES (
            @RoleId, @PermissionId, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS RolePermissionId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Delete RolePermission stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteRolePermission
    @RoleId INT,
    @PermissionId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.RolePermission 
        WHERE RoleId = @RoleId AND PermissionId = @PermissionId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Delete all RolePermissions by Role stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteRolePermissionByRole
    @RoleId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.RolePermission WHERE RoleId = @RoleId;
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Insert UserRole stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertUserRole
    @UserId INT,
    @RoleId INT,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.UserRole (
            UserId, RoleId, CreatedBy
        )
        VALUES (
            @UserId, @RoleId, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS UserRoleId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Delete UserRole stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteUserRole
    @UserId INT,
    @RoleId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.UserRole 
        WHERE UserId = @UserId AND RoleId = @RoleId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Delete all UserRoles by User stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteUserRoleByUser
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.UserRole WHERE UserId = @UserId;
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get User Roles stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUserRoles
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        r.RoleId, r.RoleName, r.RoleDescription,
        ur.CreatedDate AS AssignedDate, ur.CreatedBy AS AssignedBy
    FROM dbo.UserRole ur
    INNER JOIN dbo.Role r ON ur.RoleId = r.RoleId
    WHERE ur.UserId = @UserId AND r.IsActive = 1
    ORDER BY r.RoleName;
END;
