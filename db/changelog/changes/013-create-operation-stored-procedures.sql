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
        INSERT INTO dbo.BatchDetails (BatchId, Year, Month, Name)
        VALUES (@BatchId, YEAR(GETDATE()), MONTH(GETDATE()), @BatchName + ' Details');
        
        SET @BatchDetailsId = SCOPE_IDENTITY();
        
        -- Process SubBatchDetails if provided
        IF @SubBatchDetails IS NOT NULL
        BEGIN
            -- This would typically parse JSON and insert SubBatchDetails
            -- For now, we'll create a default sub-batch detail
            INSERT INTO dbo.SubBatchDetails (SubBatchName, BatchDetailId, BatchStatusId, Amount)
            VALUES (@BatchName + ' Sub-Batch', @BatchDetailsId, 1, 0);
        END
        
        COMMIT TRANSACTION;
        
        SELECT @BatchId AS BatchId, @BatchDetailsId AS BatchDetailId;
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
            StatusId = @PaymentStatusId,
            VPPAmount = ISNULL(@Amount, VPPAmount),
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        -- Update related SubBatchDetails status if needed
        UPDATE sbd SET
            BatchStatusId = CASE 
                WHEN @PaymentStatusId = 2 THEN 2 -- Approved
                WHEN @PaymentStatusId = 3 THEN 3 -- Rejected
                WHEN @PaymentStatusId = 4 THEN 4 -- Processed
                ELSE sbd.BatchStatusId
            END
        FROM dbo.SubBatchDetails sbd
        INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailId = sbcm.SubBatchDetailId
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
            DownloadedDate = GETDATE(),
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        -- Update FileOperationStatus to Completed
        UPDATE dbo.FileOperation SET
            FileOperationStatusId = 3, -- 3 = Completed
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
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
            Comment = @ErrorMessage,
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        -- If validation failed, update related records
        IF @IsValid = 0
        BEGIN
            -- Update related SubBatchDetails status to Failed
            UPDATE sbd SET
                BatchStatusId = 4 -- Failed status
            FROM dbo.SubBatchDetails sbd
            INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailId = sbcm.SubBatchDetailId
            WHERE sbcm.SubBatchDetailId IN (
                SELECT SubBatchDetailId 
                FROM dbo.SubBatchClientMapping 
                WHERE SubBatchDetailId IN (
                    SELECT SubBatchDetailId 
                    FROM dbo.SubBatchDetails 
                    WHERE BatchDetailId IN (
                        SELECT BatchDetailId 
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
            StatusId = @PaymentStatusId,
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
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
            StatusId = @Status,
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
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
            SubBatchDetailId = @SubBatchDetailsId,
            ClientId = @ClientId,
            StatusId = ISNULL(@Status, StatusId),
            VPPAmount = ISNULL(@Amount, VPPAmount),
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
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
            Type = ISNULL(@OperationName, Type),
            DownloadFileName = ISNULL(@FileName, DownloadFileName),
            UploadedFileName = ISNULL(@FilePath, UploadedFileName),
            FileOperationStatusId = ISNULL(@FileOperationStatusId, FileOperationStatusId),
            Comment = @ErrorMessage,
            UpdatedDate = GETDATE(),
            UpdatedBy = @ModifiedBy
        WHERE FileOperationId = @FileOperationId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
