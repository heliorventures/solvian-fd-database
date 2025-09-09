--liquibase formatted sql

--changeset account:012-create-role-permission-stored-procedures
--comment Create Role and Permission stored procedures for CRUD operations

-- Insert Role stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertRole
    @RoleName NVARCHAR(50),
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Role (
            RoleName, CreatedBy
        )
        VALUES (
            @RoleName, @CreatedBy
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
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Role SET
            RoleName = @RoleName,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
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
        RoleId, RoleName, IsActive,
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Role
    WHERE RoleId = @RoleId AND IsActive = 1;
END;

-- Get all Roles stored procedure
CREATE OR ALTER PROCEDURE dbo.GetRoles
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        RoleId, RoleName, IsActive,
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Role
    WHERE IsActive = 1
    ORDER BY RoleName;
END;

-- Delete Role stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteRole
    @RoleId INT,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Role SET
            IsActive = 0,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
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
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Permission (
            PermissionName, CreatedBy
        )
        VALUES (
            @PermissionName, @CreatedBy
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
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Permission SET
            PermissionName = @PermissionName,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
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
        PermissionId, PermissionName, IsActive,
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Permission
    WHERE PermissionId = @PermissionId AND IsActive = 1;
END;

-- Get all Permissions stored procedure
CREATE OR ALTER PROCEDURE dbo.GetPermissions
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        PermissionId, PermissionName, IsActive,
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Permission
    WHERE IsActive = 1
    ORDER BY PermissionName;
END;

-- Delete Permission stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeletePermission
    @PermissionId INT,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Permission SET
            IsActive = 0,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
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
            RoleId, PermissionId, IsActive, UpdatedBy
        )
        VALUES (
            @RoleId, @PermissionId, 1, @CreatedBy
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
            UserId, RoleId, IsActive, UpdatedBy
        )
        VALUES (
            @UserId, @RoleId, 1, @CreatedBy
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
        r.RoleId, r.RoleName,
        ur.UpdatedDate AS AssignedDate, ur.UpdatedBy AS AssignedBy
    FROM dbo.UserRole ur
    INNER JOIN dbo.Role r ON ur.RoleId = r.RoleId
    WHERE ur.UserId = @UserId AND r.IsActive = 1 AND ur.IsActive = 1
    ORDER BY r.RoleName;
END;
