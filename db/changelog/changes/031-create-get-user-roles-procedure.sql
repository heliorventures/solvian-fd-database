--liquibase formatted sql

--changeset kabinator:030-create-get-user-roles-procedure
--comment Create GetUserRoles stored procedure to retrieve active user roles

-- Create stored procedure to get user roles
IF OBJECT_ID('[dbo].[GetUserRoles]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[GetUserRoles]
GO

CREATE PROCEDURE [dbo].[GetUserRoles]
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT * FROM dbo.UserRole WHERE UserId = @UserId AND IsActive = 1
END
GO
