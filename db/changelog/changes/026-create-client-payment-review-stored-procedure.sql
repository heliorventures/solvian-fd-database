--liquibase formatted sql

--changeset kabinator:026-create-client-payment-review-stored-procedure
--comment Create stored procedure to get sub batch client mapping data by file operation id

-- Create GetSubBatchClientMappingByFileOperationId stored procedure
CREATE PROCEDURE [dbo].[GetSubBatchClientMappingByFileOperationId]
    @FileOperationId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validate input parameter
        IF @FileOperationId IS NULL OR @FileOperationId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid FileOperationId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END

        -- Check if FileOperationId exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[FileOperation] WHERE FileOperationId = @FileOperationId)
        BEGIN
            RAISERROR('Record not found: FileOperationId %d does not exist.', 16, 1, @FileOperationId);
            RETURN;
        END

        -- Get client payment status data for review
        SELECT 
            sbcm.SubBatchClientMappingId,
            ISNULL(c.CompanyName, '') + ISNULL(c.FDNumber, '') AS Title,
            c.ClientName,
            c.BankName,
            c.AccountNumber,
            c.IFSCCode,
            CASE 
                WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount 
                ELSE sbcm.NCLTAmount 
            END AS Amount,
            ISNULL(cps.StatusName, 'Pending') AS [Status]
        FROM [dbo].[FileOperation] fo
        INNER JOIN [dbo].[SubBatchClientMapping] sbcm ON fo.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN [dbo].[Client] c ON sbcm.ClientId = c.ClientId
        LEFT JOIN [dbo].[ClientPaymentStatus] cps ON sbcm.StatusId = cps.ClientPaymentStatusId
        WHERE fo.FileOperationId = @FileOperationId
        ORDER BY c.ClientName;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
