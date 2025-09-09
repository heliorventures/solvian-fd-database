--liquibase formatted sql

--changeset account:007-create-user-stored-procedures
--comment Create User stored procedures for CRUD operations

-- Insert User stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertUser
    @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(255),
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.[User] (
            Username, PasswordHash, FirstName, LastName, Email, CreatedBy
        )
        VALUES (
            @Username, @PasswordHash, @FirstName, @LastName, @Email, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS UserId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update User stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateUser
    @UserId INT,
    @Username NVARCHAR(50),
    @PasswordHash NVARCHAR(255) = NULL,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @Email NVARCHAR(100),
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.[User] SET
            Username = @Username,
            PasswordHash = ISNULL(@PasswordHash, PasswordHash),
            FirstName = @FirstName,
            LastName = @LastName,
            Email = @Email,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE UserId = @UserId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get User by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUserById
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserId, Username, FirstName, LastName, Email, IsActive, 
        LastLoginDate, CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.[User]
    WHERE UserId = @UserId AND IsActive = 1;
END;

-- Get User by Username stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUserByUsername
    @Username NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserId, Username, PasswordHash, FirstName, LastName, Email, IsActive, 
        LastLoginDate, CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.[User]
    WHERE Username = @Username AND IsActive = 1;
END;

-- Get all Users stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUsers
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserId, Username, FirstName, LastName, Email, IsActive, 
        LastLoginDate, CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.[User]
    WHERE IsActive = 1
    ORDER BY FirstName, LastName;
END;

-- Delete User stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteUser
    @UserId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.[User] SET
            IsActive = 0,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE UserId = @UserId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Last Login Date stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateUserLastLogin
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.[User] SET
            LastLoginDate = GETUTCDATE()
        WHERE UserId = @UserId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
