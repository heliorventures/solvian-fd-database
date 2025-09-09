--liquibase formatted sql

--changeset account:015-create-dashboard-statistics-stored-procedures
--comment Create Dashboard Statistics and reporting stored procedures

-- Get Dashboard Statistics stored procedure
CREATE OR ALTER PROCEDURE dbo.GetDashboardStatistics
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Get total counts and statistics
    SELECT 
        -- Batch Statistics
        (SELECT COUNT(*) FROM dbo.Batch) AS TotalBatches,
        (SELECT COUNT(*) FROM dbo.Batch WHERE BatchStatusId = 1) AS PendingBatches,
        (SELECT COUNT(*) FROM dbo.Batch WHERE BatchStatusId = 2) AS ProcessingBatches,
        (SELECT COUNT(*) FROM dbo.Batch WHERE BatchStatusId = 3) AS CompletedBatches,
        (SELECT COUNT(*) FROM dbo.Batch WHERE BatchStatusId = 4) AS FailedBatches,
        
        -- Client Statistics
        (SELECT COUNT(*) FROM dbo.Client WHERE IsActive = 1) AS TotalActiveClients,
        (SELECT COUNT(*) FROM dbo.Client WHERE IsActive = 0) AS InactiveClients,
        
        -- User Statistics
        (SELECT COUNT(*) FROM dbo.[User] WHERE IsActive = 1) AS TotalActiveUsers,
        (SELECT COUNT(*) FROM dbo.[User] WHERE LastLoginDate >= DATEADD(day, -30, GETUTCDATE())) AS ActiveUsersLast30Days,
        
        -- File Operation Statistics
        (SELECT COUNT(*) FROM dbo.FileOperation) AS TotalFileOperations,
        (SELECT COUNT(*) FROM dbo.FileOperation WHERE FileOperationStatusId = 1) AS PendingFileOperations,
        (SELECT COUNT(*) FROM dbo.FileOperation WHERE FileOperationStatusId = 2) AS ProcessingFileOperations,
        (SELECT COUNT(*) FROM dbo.FileOperation WHERE FileOperationStatusId = 3) AS CompletedFileOperations,
        (SELECT COUNT(*) FROM dbo.FileOperation WHERE FileOperationStatusId = 4) AS FailedFileOperations,
        
        -- Payment Statistics
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping) AS TotalClientMappings,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE StatusId = 1) AS PendingPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE StatusId = 2) AS ApprovedPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE StatusId = 3) AS RejectedPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE StatusId = 4) AS ProcessedPayments,
        
        -- Financial Statistics
        (SELECT ISNULL(SUM(VPPAmount + NCLTAmount), 0) FROM dbo.SubBatchClientMapping WHERE StatusId = 4) AS TotalProcessedAmount,
        (SELECT ISNULL(SUM(VPPAmount + NCLTAmount), 0) FROM dbo.SubBatchClientMapping WHERE StatusId = 2) AS TotalApprovedAmount,
        (SELECT ISNULL(SUM(VPPAmount + NCLTAmount), 0) FROM dbo.SubBatchClientMapping WHERE StatusId = 1) AS TotalPendingAmount;
END;

-- Get Client Payment Status for Review stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientPaymentStatusForReview
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @StatusId INT = NULL,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredPayments AS (
        SELECT 
            sbcm.SubBatchClientMappingId,
            sbcm.SubBatchDetailId,
            sbcm.ClientId,
            sbcm.StatusId,
            sbcm.VPPAmount,
            sbcm.NCLTAmount,
            c.ClientName,
            c.CompanyName,
            c.FDNumber,
            c.BankName,
            c.AccountNumber,
            c.IFSCCode,
            c.Email,
            c.ContactNumber,
            cps.StatusName AS PaymentStatusName,
            sbcm.CreatedDate,
            sbcm.UpdatedBy,
            sbcm.UpdatedDate,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'ASC' THEN c.ClientName END ASC,
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'DESC' THEN c.ClientName END DESC,
                    CASE WHEN @SortColumn = 'VPPAmount' AND @SortDirection = 'ASC' THEN sbcm.VPPAmount END ASC,
                    CASE WHEN @SortColumn = 'VPPAmount' AND @SortDirection = 'DESC' THEN sbcm.VPPAmount END DESC,
                    CASE WHEN @SortColumn = 'NCLTAmount' AND @SortDirection = 'ASC' THEN sbcm.NCLTAmount END ASC,
                    CASE WHEN @SortColumn = 'NCLTAmount' AND @SortDirection = 'DESC' THEN sbcm.NCLTAmount END DESC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'ASC' THEN cps.StatusName END ASC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'DESC' THEN cps.StatusName END DESC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN sbcm.CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN sbcm.CreatedDate END DESC
            ) AS RowNum
        FROM dbo.SubBatchClientMapping sbcm
        INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
        LEFT JOIN dbo.ClientPaymentStatus cps ON sbcm.StatusId = cps.ClientPaymentStatusId
        WHERE (@StatusId IS NULL OR sbcm.StatusId = @StatusId)
        AND (@SearchTerm IS NULL OR 
             c.ClientName LIKE '%' + @SearchTerm + '%' OR 
             c.CompanyName LIKE '%' + @SearchTerm + '%' OR
             c.FDNumber LIKE '%' + @SearchTerm + '%' OR
             c.Email LIKE '%' + @SearchTerm + '%' OR
             c.BankName LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        SubBatchClientMappingId,
        SubBatchDetailId,
        ClientId,
        StatusId,
        VPPAmount,
        NCLTAmount,
        ClientName,
        CompanyName,
        FDNumber,
        BankName,
        AccountNumber,
        IFSCCode,
        Email,
        ContactNumber,
        PaymentStatusName,
        CreatedDate,
        UpdatedBy,
        UpdatedDate
    FROM FilteredPayments
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.SubBatchClientMapping sbcm
    INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
    WHERE (@StatusId IS NULL OR sbcm.StatusId = @StatusId)
    AND (@SearchTerm IS NULL OR 
         c.ClientName LIKE '%' + @SearchTerm + '%' OR 
         c.CompanyName LIKE '%' + @SearchTerm + '%' OR
         c.FDNumber LIKE '%' + @SearchTerm + '%' OR
         c.Email LIKE '%' + @SearchTerm + '%' OR
         c.BankName LIKE '%' + @SearchTerm + '%');
END;

-- Get all Client Payment Statuses stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAllClientPaymentStatuses
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ClientPaymentStatusId, StatusName, Description, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.ClientPaymentStatus
    WHERE IsActive = 1
    ORDER BY StatusName;
END;

-- Get File Operation by SubBatch Details ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetFileOperationBySubBatchDetailsId
    @SubBatchDetailsId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        fo.FileOperationId, fo.OperationName, fo.FileName, fo.FilePath, fo.FileSize,
        fo.FileOperationStatusId, fo.ProcessedRecords, fo.TotalRecords, fo.ErrorMessage,
        fos.StatusName, fos.Description AS StatusDescription,
        fo.CreatedDate, fo.CreatedBy, fo.ModifiedDate, fo.ModifiedBy
    FROM dbo.FileOperation fo
    INNER JOIN dbo.FileOperationStatus fos ON fo.FileOperationStatusId = fos.FileOperationStatusId
    WHERE fo.FileOperationId IN (
        SELECT DISTINCT fo2.FileOperationId
        FROM dbo.FileOperation fo2
        INNER JOIN dbo.SubBatchDetails sbd ON fo2.FileOperationId = sbd.SubBatchDetailsId -- Assuming relationship
        WHERE sbd.SubBatchDetailsId = @SubBatchDetailsId
    );
END;

-- Get SubBatch Client Mapping by File Operation ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetSubBatchClientMappingByFileOperationId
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
            AND ((fo.Type = 'VPP' AND sbcm.VPPAmount > 0) OR (fo.Type = 'NCLT' AND sbcm.NCLTAmount > 0))
        ORDER BY c.ClientName;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
