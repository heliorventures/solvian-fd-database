--liquibase formatted sql

--changeset kabinator:024-create-updateconfigurationbykey-stored-procedure
--comment Create UpdateConfigurationByKey stored procedure

-- Create UpdateConfigurationByKey Stored Procedure
IF OBJECT_ID('dbo.UpdateConfigurationByKey', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateConfigurationByKey
GO
CREATE PROCEDURE [dbo].[UpdateConfigurationByKey]
    @ConfigurationId VARCHAR(100),
    @Value NVARCHAR(MAX),
    @UpdatedBy NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

     UPDATE  [dbo].[Configuration]
     SET   [Value] = @Value
          ,[UpdatedDate] = GETDATE()
          ,[UpdatedBy] = @UpdatedBy
     WHERE  ConfigurationId = @ConfigurationId

END
GO
