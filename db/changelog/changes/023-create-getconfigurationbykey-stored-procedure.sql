--liquibase formatted sql

--changeset kabinator:023-create-getconfigurationbykey-stored-procedure
--comment Create GetConfigurationByKey stored procedure

-- Create GetConfigurationByKey Stored Procedure
IF OBJECT_ID('dbo.GetConfigurationByKey', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetConfigurationByKey
GO
CREATE PROCEDURE [dbo].[GetConfigurationByKey]
    @Key VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ConfigurationId]
          ,[Key]
          ,[Value]
          ,[CreatedDate]
          ,[CreatedBy]
          ,[UpdatedDate]
          ,[UpdatedBy]
     FROM [dbo].[Configuration]
     WHERE (@Key IS NULL OR [Key] = @Key)
END
GO
