--liquibase formatted sql

--changeset account:007-create-user-stored-procedures
--comment Create User stored procedures for CRUD operations

-- Insert User stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertUser
    @UserName NVARCHAR(50),
    @Password NVARCHAR(255),
    @EmailId NVARCHAR(100),
    @ContactNumber NVARCHAR(20) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.[User] (
            UserName, Password, EmailId, ContactNumber, CreatedBy
        )
        VALUES (
            @UserName, @Password, @EmailId, @ContactNumber, @CreatedBy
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
    @UserName NVARCHAR(50),
    @Password NVARCHAR(255) = NULL,
    @EmailId NVARCHAR(100),
    @ContactNumber NVARCHAR(20) = NULL,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.[User] SET
            UserName = @UserName,
            Password = ISNULL(@Password, Password),
            EmailId = @EmailId,
            ContactNumber = @ContactNumber,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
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
        UserId, UserName, EmailId, ContactNumber, IsActive, 
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.[User]
    WHERE UserId = @UserId AND IsActive = 1;
END;

-- Get User by Username stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUserByUsername
    @UserName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserId, UserName, Password, EmailId, ContactNumber, IsActive, 
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.[User]
    WHERE UserName = @UserName AND IsActive = 1;
END;

-- Get all Users stored procedure
CREATE OR ALTER PROCEDURE dbo.GetUsers
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        UserId, UserName, EmailId, ContactNumber, IsActive, 
        CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.[User]
    WHERE IsActive = 1
    ORDER BY UserName;
END;

-- Delete User stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteUser
    @UserId INT,
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.[User] SET
            IsActive = 0,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
        WHERE UserId = @UserId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
