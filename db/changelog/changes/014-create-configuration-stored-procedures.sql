--liquibase formatted sql

--changeset account:014-create-configuration-stored-procedures
--comment Create Configuration stored procedures for system settings management

-- Get Configuration by Key stored procedure
CREATE OR ALTER PROCEDURE dbo.GetConfigurationByKey
    @Key NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ConfigurationId, [Key], Value, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Configuration
    WHERE [Key] = @Key;
END;

-- Update Configuration by Key stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateConfigurationByKey
    @Key NVARCHAR(100),
    @Value NVARCHAR(MAX),
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Check if configuration exists
        IF EXISTS (SELECT 1 FROM dbo.Configuration WHERE [Key] = @Key)
        BEGIN
            -- Update existing configuration
            UPDATE dbo.Configuration SET
                Value = @Value,
                UpdatedDate = GETDATE(),
                UpdatedBy = @UpdatedBy
            WHERE [Key] = @Key;
        END
        ELSE
        BEGIN
            -- Insert new configuration
            INSERT INTO dbo.Configuration ([Key], Value, CreatedBy)
            VALUES (@Key, @Value, @UpdatedBy);
        END
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get all Configurations stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAllConfigurations
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ConfigurationId, [Key], Value, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy
    FROM dbo.Configuration
    ORDER BY [Key];
END;

-- Insert Configuration stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertConfiguration
    @Key NVARCHAR(100),
    @Value NVARCHAR(MAX),
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Configuration (
            [Key], Value, CreatedBy
        )
        VALUES (
            @Key, @Value, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS ConfigurationId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Configuration stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateConfiguration
    @ConfigurationId INT,
    @Key NVARCHAR(100),
    @Value NVARCHAR(MAX),
    @UpdatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Configuration SET
            [Key] = @Key,
            Value = @Value,
            UpdatedDate = GETDATE(),
            UpdatedBy = @UpdatedBy
        WHERE ConfigurationId = @ConfigurationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
