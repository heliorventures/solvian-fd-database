--liquibase formatted sql

--changeset kabinator:028-update-client-payment-after-review-procedure
--comment Create OperationClientPaymentFinalize stored procedure and ensure Completed status exists in FileOperationStatus

-- Create stored procedure to finalize operation client payment
IF OBJECT_ID('[dbo].[OperationClientPaymentFinalize]', 'P') IS NOT NULL
    DROP PROCEDURE dbo.[OperationClientPaymentFinalize]
GO

CREATE PROCEDURE [dbo].[OperationClientPaymentFinalize]
    @FileOperationId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SubBatchDetailId INT;
    DECLARE @CompletedBatchStatusId INT;
    DECLARE @CompletedFileOperationStatusId INT;
	DECLARE @CompletedClientPaymentStatusId INT;

    -- Get the SubBatchDetailId from FileOperationId
    SELECT @SubBatchDetailId = SubBatchDetailId
    FROM dbo.FileOperation
    WHERE FileOperationId = @FileOperationId;

    -- Get Completed status ids
    SELECT @CompletedBatchStatusId = BatchStatusId
    FROM dbo.BatchStatus
    WHERE StatusName = 'Completed';

    SELECT @CompletedFileOperationStatusId = FileOperationStatusId
    FROM dbo.FileOperationStatus
    WHERE [Name] = 'Completed';
	
	SELECT @CompletedClientPaymentStatusId = ClientPaymentStatusId
	FROM dbo.ClientPaymentStatus
	WHERE StatusName = 'Completed'
    BEGIN TRANSACTION;

    -- Update Client payments
    UPDATE c
    SET 
        c.AmountPaid = c.AmountPaid + 
                       CASE WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount ELSE sbcm.NCLTAmount END,
        c.Tenure = c.Tenure - 1,
        c.VPPPaid = c.VPPPaid + 
                    CASE WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount ELSE 0 END,
        c.NCLTPaid = c.NCLTPaid + 
                     CASE WHEN fo.Type = 'VPP' THEN 0 ELSE sbcm.NCLTAmount END
    FROM dbo.FileOperation fo
    INNER JOIN dbo.SubBatchClientMapping sbcm 
        ON fo.SubBatchDetailId = sbcm.SubBatchDetailId 
       AND sbcm.StatusId = @CompletedClientPaymentStatusId 
    INNER JOIN dbo.Client c 
        ON sbcm.ClientId = c.ClientId
    WHERE fo.FileOperationId = @FileOperationId;

    -- Update FileOperation to Completed
    UPDATE dbo.FileOperation
    SET FileOperationStatusId = @CompletedFileOperationStatusId
    WHERE FileOperationId = @FileOperationId;

    -- If all FileOperations under SubBatchDetail are completed → update SubBatch
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FileOperation
        WHERE SubBatchDetailId = @SubBatchDetailId
          AND FileOperationStatusId <> @CompletedFileOperationStatusId
    )
    BEGIN
        UPDATE dbo.SubBatchDetails
        SET BatchStatusId = @CompletedBatchStatusId
        WHERE SubBatchDetailId = @SubBatchDetailId;
    END

    COMMIT TRANSACTION;
END;
GO

-- Ensure 'Completed' status exists in FileOperationStatus table
IF NOT EXISTS (SELECT 1 from [dbo].[FileOperationStatus] WHERE [Name] = 'Completed')
BEGIN 
	INSERT INTO [dbo].[FileOperationStatus](Name) values ('Completed');
END
-- Ensure 'Completed' status exists in FileOperationStatus table
IF NOT EXISTS (SELECT 1 from [dbo].[FileOperationStatus] WHERE [Name] = 'ReviewCompleted')
BEGIN 
	INSERT INTO [dbo].[FileOperationStatus](Name) values ('ReviewCompleted');
END
