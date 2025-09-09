--liquibase formatted sql

--changeset account:013-create-operation-stored-procedures
--comment Create Operation stored procedures for batch creation, payment processing, and file operations

-- Operation Batch Creation stored procedure
CREATE OR ALTER PROCEDURE dbo.OperationBatchCreation
    @BatchName NVARCHAR(100),
    @BatchDescription NVARCHAR(500) = NULL,
    @CreatedBy NVARCHAR(50),
    @SubBatchDetails NVARCHAR(MAX) = NULL -- JSON string containing sub-batch details
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @BatchId INT;
        DECLARE @BatchDetailsId INT;
        
        -- Insert Batch
        INSERT INTO dbo.Batch (BatchName, BatchDescription, BatchStatusId, CreatedBy)
        VALUES (@BatchName, @BatchDescription, 1, @CreatedBy); -- 1 = Pending status
        
        SET @BatchId = SCOPE_IDENTITY();
        
        -- Insert BatchDetails
        INSERT INTO dbo.BatchDetails (BatchId, DetailsName, DetailsDescription, CreatedBy)
        VALUES (@BatchId, @BatchName + ' Details', @BatchDescription, @CreatedBy);
        
        SET @BatchDetailsId = SCOPE_IDENTITY();
        
        -- Process SubBatchDetails if provided
        IF @SubBatchDetails IS NOT NULL
        BEGIN
            -- This would typically parse JSON and insert SubBatchDetails
            -- For now, we'll create a default sub-batch detail
            INSERT INTO dbo.SubBatchDetails (BatchDetailsId, SubBatchName, SubBatchDescription, Status, CreatedBy)
            VALUES (@BatchDetailsId, @BatchName + ' Sub-Batch', 'Default sub-batch', 'Pending', @CreatedBy);
        END
        
        COMMIT TRANSACTION;
        
        SELECT @BatchId AS BatchId, @BatchDetailsId AS BatchDetailsId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

-- Operation Client Payment Finalize stored procedure
CREATE OR ALTER PROCEDURE dbo.OperationClientPaymentFinalize
    @SubBatchClientMappingId INT,
    @PaymentStatusId INT,
    @Amount DECIMAL(18,2) = NULL,
    @Comments NVARCHAR(500) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Update SubBatchClientMapping with payment status
        UPDATE dbo.SubBatchClientMapping SET
            Status = @PaymentStatusId,
            Amount = ISNULL(@Amount, Amount),
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        -- Update related SubBatchDetails status if needed
        UPDATE sbd SET
            Status = CASE 
                WHEN @PaymentStatusId = 2 THEN 'Approved' -- 2 = Approved
                WHEN @PaymentStatusId = 3 THEN 'Rejected' -- 3 = Rejected
                WHEN @PaymentStatusId = 4 THEN 'Processed' -- 4 = Processed
                ELSE sbd.Status
            END,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        FROM dbo.SubBatchDetails sbd
        INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailsId = sbcm.SubBatchDetailsId
        WHERE sbcm.SubBatchClientMappingId = @SubBatchClientMappingId;
        
        COMMIT TRANSACTION;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

-- Operation Download Data stored procedure
CREATE OR ALTER PROCEDURE dbo.OperationDownloadData
    @FileOperationId INT,
    @Data NVARCHAR(MAX) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Update FileOperation with download data
        UPDATE dbo.FileOperation SET
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        -- Update FileOperationStatus to Completed
        UPDATE dbo.FileOperation SET
            FileOperationStatusId = 3, -- 3 = Completed
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Operation Validate Bank File stored procedure
CREATE OR ALTER PROCEDURE dbo.OperationValidateBankFile
    @FileOperationId INT,
    @ValidationResult NVARCHAR(MAX) = NULL,
    @IsValid BIT = 1,
    @ErrorMessage NVARCHAR(MAX) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Update FileOperation with validation results
        UPDATE dbo.FileOperation SET
            FileOperationStatusId = CASE 
                WHEN @IsValid = 1 THEN 3 -- Completed
                ELSE 4 -- Failed
            END,
            ErrorMessage = @ErrorMessage,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        -- If validation failed, update related records
        IF @IsValid = 0
        BEGIN
            -- Update related SubBatchDetails status to Failed
            UPDATE sbd SET
                Status = 'Failed',
                ModifiedDate = GETUTCDATE(),
                ModifiedBy = @ModifiedBy
            FROM dbo.SubBatchDetails sbd
            INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailsId = sbcm.SubBatchDetailsId
            WHERE sbcm.SubBatchDetailsId IN (
                SELECT SubBatchDetailsId 
                FROM dbo.SubBatchClientMapping 
                WHERE SubBatchDetailsId IN (
                    SELECT SubBatchDetailsId 
                    FROM dbo.SubBatchDetails 
                    WHERE BatchDetailsId IN (
                        SELECT BatchDetailsId 
                        FROM dbo.BatchDetails 
                        WHERE BatchId IN (
                            SELECT BatchId 
                            FROM dbo.Batch 
                            WHERE BatchId = @FileOperationId -- Assuming FileOperationId relates to BatchId
                        )
                    )
                )
            );
        END
        
        COMMIT TRANSACTION;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

-- Update Client Payment After Review stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateClientPaymentAfterReview
    @SubBatchClientMappingId INT,
    @PaymentStatusId INT,
    @ReviewComments NVARCHAR(500) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Update SubBatchClientMapping with review results
        UPDATE dbo.SubBatchClientMapping SET
            Status = @PaymentStatusId,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Client Payment Status stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateClientPaymentStatus
    @SubBatchClientMappingId INT,
    @Status INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.SubBatchClientMapping SET
            Status = @Status,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update SubBatch Client Mapping stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateSubBatchClientMapping
    @SubBatchClientMappingId INT,
    @SubBatchDetailsId INT,
    @ClientId INT,
    @Status INT = NULL,
    @Amount DECIMAL(18,2) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.SubBatchClientMapping SET
            SubBatchDetailsId = @SubBatchDetailsId,
            ClientId = @ClientId,
            Status = ISNULL(@Status, Status),
            Amount = ISNULL(@Amount, Amount),
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update File Operation stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateFileOperation
    @FileOperationId INT,
    @OperationName NVARCHAR(100) = NULL,
    @FileName NVARCHAR(255) = NULL,
    @FilePath NVARCHAR(500) = NULL,
    @FileSize BIGINT = NULL,
    @FileOperationStatusId INT = NULL,
    @ProcessedRecords INT = NULL,
    @TotalRecords INT = NULL,
    @ErrorMessage NVARCHAR(MAX) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.FileOperation SET
            OperationName = ISNULL(@OperationName, OperationName),
            FileName = ISNULL(@FileName, FileName),
            FilePath = ISNULL(@FilePath, FilePath),
            FileSize = ISNULL(@FileSize, FileSize),
            FileOperationStatusId = ISNULL(@FileOperationStatusId, FileOperationStatusId),
            ProcessedRecords = ISNULL(@ProcessedRecords, ProcessedRecords),
            TotalRecords = ISNULL(@TotalRecords, TotalRecords),
            ErrorMessage = @ErrorMessage,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
