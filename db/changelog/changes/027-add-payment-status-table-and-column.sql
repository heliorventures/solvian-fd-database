--liquibase formatted sql

--changeset kabinator:027-add-payment-status-table-and-column
--comment Create ClientPaymentStatus table and add Status column to SubBatchClientMapping with foreign key constraint

-- Create ClientPaymentStatus table
CREATE TABLE dbo.ClientPaymentStatus (
    ClientPaymentStatusId INT IDENTITY(1,1) PRIMARY KEY,
    StatusName NVARCHAR(50) NOT NULL UNIQUE,
    StatusDescription NVARCHAR(255) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    DisplayOrder INT NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CreatedBy NVARCHAR(100) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(100) NULL
);

-- Insert default payment status values
INSERT INTO dbo.ClientPaymentStatus (StatusName, StatusDescription, DisplayOrder, CreatedBy)
VALUES 
    ('Pending', 'Payment is pending processing', 1, 'SYSTEM'),
    ('Processing', 'Payment is currently being processed', 2, 'SYSTEM'),
    ('Completed', 'Payment has been completed successfully', 3, 'SYSTEM'),
    ('Failed', 'Payment processing failed', 4, 'SYSTEM'),
    ('Cancelled', 'Payment was cancelled', 5, 'SYSTEM'),
    ('On Hold', 'Payment is on hold pending review', 6, 'SYSTEM');

-- Add Status column to SubBatchClientMapping table
ALTER TABLE dbo.SubBatchClientMapping
ADD StatusId INT NULL;

-- Add foreign key constraint
ALTER TABLE dbo.SubBatchClientMapping
ADD CONSTRAINT FK_SubBatchClientMapping_ClientPaymentStatus 
FOREIGN KEY (StatusId) REFERENCES dbo.ClientPaymentStatus(ClientPaymentStatusId);

-- Update existing records to have default 'Pending' status
UPDATE dbo.SubBatchClientMapping 
SET StatusId = (SELECT ClientPaymentStatusId FROM dbo.ClientPaymentStatus WHERE StatusName = 'Pending')
WHERE StatusId IS NULL;

-- Create index on StatusId for better performance
CREATE NONCLUSTERED INDEX IX_SubBatchClientMapping_StatusId 
ON dbo.SubBatchClientMapping (StatusId);

-- Create stored procedure to get all payment statuses
CREATE PROCEDURE [dbo].[GetAllClientPaymentStatuses]
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ClientPaymentStatusId,
        StatusName,
        StatusDescription,
        IsActive,
        DisplayOrder,
        CreatedDate,
        CreatedBy,
        UpdatedDate,
        UpdatedBy
    FROM dbo.ClientPaymentStatus
    WHERE IsActive = 1
    ORDER BY DisplayOrder, StatusName;
END;

-- Create stored procedure to update sub batch client mapping
CREATE PROCEDURE [dbo].[UpdateSubBatchClientMapping]
    @SubBatchClientMappingId INT,
    @StatusId INT,
    @UpdatedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate input parameters
        IF @SubBatchClientMappingId IS NULL OR @SubBatchClientMappingId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid SubBatchClientMappingId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END
        
        IF @StatusId IS NULL OR @StatusId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid StatusId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END
        
        -- Check if SubBatchClientMappingId exists
        IF NOT EXISTS (SELECT 1 FROM dbo.SubBatchClientMapping WHERE SubBatchClientMappingId = @SubBatchClientMappingId)
        BEGIN
            RAISERROR('Record not found: SubBatchClientMappingId %d does not exist.', 16, 1, @SubBatchClientMappingId);
            RETURN;
        END
        
        -- Check if StatusId exists
        IF NOT EXISTS (SELECT 1 FROM dbo.ClientPaymentStatus WHERE ClientPaymentStatusId = @StatusId AND IsActive = 1)
        BEGIN
            RAISERROR('Record not found: StatusId %d does not exist or is not active.', 16, 1, @StatusId);
            RETURN;
        END
        
        -- Update the status
        UPDATE dbo.SubBatchClientMapping
        SET 
            StatusId = @StatusId,
            UpdatedDate = GETDATE()
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        -- If updating to 'Completed' status, set PaymentDate
        IF EXISTS (SELECT 1 FROM dbo.ClientPaymentStatus WHERE ClientPaymentStatusId = @StatusId AND StatusName = 'Completed')
        BEGIN
            UPDATE dbo.SubBatchClientMapping
            SET PaymentDate = GETDATE()
            WHERE SubBatchClientMappingId = @SubBatchClientMappingId AND PaymentDate IS NULL;
        END
        
        PRINT 'Client payment status updated successfully.';
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
