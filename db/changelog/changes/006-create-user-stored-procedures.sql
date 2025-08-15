--liquibase formatted sql

--changeset kabinator:006-create-user-stored-procedures
--comment Create User stored procedures

-- InsertUser Stored Procedure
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
    INSERT INTO dbo.[User] (UserName, [Password], EmailId, ContactNumber, IsActive, CreatedDate, CreatedBy)
    VALUES (@UserName, @Password, @EmailId, @ContactNumber, @IsActive, @CreatedDate, @CreatedBy)
END
GO

-- UpdateUser Stored Procedure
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
    UPDATE dbo.[User]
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

-- DeleteUser Stored Procedure
IF OBJECT_ID('dbo.DeleteUser', 'P') IS NOT NULL
    DROP PROCEDURE dbo.DeleteUser
GO
CREATE PROCEDURE dbo.DeleteUser
    @UserId INT
AS
BEGIN
    UPDATE dbo.[User]
    SET IsActive = 0,
        UpdatedDate = GETDATE(),
        UpdatedBy = SYSTEM_USER
    WHERE UserId = @UserId
END
GO

-- GetUserById Stored Procedure
IF OBJECT_ID('dbo.GetUserById', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetUserById
GO
CREATE PROCEDURE dbo.GetUserById
    @UserId INT
AS
BEGIN
    SELECT * FROM dbo.[User] WHERE UserId = @UserId AND IsActive = 1
END
GO

-- GetUsers Stored Procedure
IF OBJECT_ID('dbo.GetUsers', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetUsers
GO
CREATE PROCEDURE dbo.GetUsers
AS
BEGIN
    SELECT * FROM dbo.[User] WHERE IsActive = 1
END
GO
