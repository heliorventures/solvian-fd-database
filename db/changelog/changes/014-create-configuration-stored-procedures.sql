--liquibase formatted sql

--changeset account:014-create-configuration-stored-procedures
--comment Create Configuration stored procedures for system settings management

-- Get Configuration by Key stored procedure
CREATE OR ALTER PROCEDURE dbo.GetConfigurationByKey
    @ConfigKey NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ConfigurationId, ConfigKey, ConfigValue, Description, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Configuration
    WHERE ConfigKey = @ConfigKey AND IsActive = 1;
END;

-- Update Configuration by Key stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateConfigurationByKey
    @ConfigKey NVARCHAR(100),
    @ConfigValue NVARCHAR(MAX),
    @Description NVARCHAR(500) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Check if configuration exists
        IF EXISTS (SELECT 1 FROM dbo.Configuration WHERE ConfigKey = @ConfigKey)
        BEGIN
            -- Update existing configuration
            UPDATE dbo.Configuration SET
                ConfigValue = @ConfigValue,
                Description = ISNULL(@Description, Description),
                ModifiedDate = GETUTCDATE(),
                ModifiedBy = @ModifiedBy
            WHERE ConfigKey = @ConfigKey;
        END
        ELSE
        BEGIN
            -- Insert new configuration
            INSERT INTO dbo.Configuration (ConfigKey, ConfigValue, Description, CreatedBy)
            VALUES (@ConfigKey, @ConfigValue, @Description, @ModifiedBy);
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
        ConfigurationId, ConfigKey, ConfigValue, Description, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.Configuration
    WHERE IsActive = 1
    ORDER BY ConfigKey;
END;

-- Insert Configuration stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertConfiguration
    @ConfigKey NVARCHAR(100),
    @ConfigValue NVARCHAR(MAX),
    @Description NVARCHAR(500) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Configuration (
            ConfigKey, ConfigValue, Description, CreatedBy
        )
        VALUES (
            @ConfigKey, @ConfigValue, @Description, @CreatedBy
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
    @ConfigKey NVARCHAR(100),
    @ConfigValue NVARCHAR(MAX),
    @Description NVARCHAR(500) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Configuration SET
            ConfigKey = @ConfigKey,
            ConfigValue = @ConfigValue,
            Description = @Description,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE ConfigurationId = @ConfigurationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Delete Configuration stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteConfiguration
    @ConfigurationId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Configuration SET
            IsActive = 0,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE ConfigurationId = @ConfigurationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
