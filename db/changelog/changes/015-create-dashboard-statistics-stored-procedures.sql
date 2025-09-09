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
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE Status = 1) AS PendingPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE Status = 2) AS ApprovedPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE Status = 3) AS RejectedPayments,
        (SELECT COUNT(*) FROM dbo.SubBatchClientMapping WHERE Status = 4) AS ProcessedPayments,
        
        -- Financial Statistics
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.SubBatchClientMapping WHERE Status = 4) AS TotalProcessedAmount,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.SubBatchClientMapping WHERE Status = 2) AS TotalApprovedAmount,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.SubBatchClientMapping WHERE Status = 1) AS TotalPendingAmount;
END;

-- Get Client Payment Status for Review stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientPaymentStatusForReview
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @Status INT = NULL,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredPayments AS (
        SELECT 
            sbcm.SubBatchClientMappingId,
            sbcm.SubBatchDetailsId,
            sbcm.ClientId,
            sbcm.Status,
            sbcm.Amount,
            c.ClientCode,
            c.ClientName,
            c.Email,
            c.Phone,
            sbd.SubBatchName,
            sbd.SubBatchDescription,
            bd.DetailsName,
            b.BatchName,
            cps.StatusName AS PaymentStatusName,
            sbcm.CreatedDate,
            sbcm.CreatedBy,
            sbcm.ModifiedDate,
            sbcm.ModifiedBy,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'ASC' THEN c.ClientName END ASC,
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'DESC' THEN c.ClientName END DESC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'ASC' THEN sbcm.Amount END ASC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'DESC' THEN sbcm.Amount END DESC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'ASC' THEN cps.StatusName END ASC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'DESC' THEN cps.StatusName END DESC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN sbcm.CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN sbcm.CreatedDate END DESC
            ) AS RowNum
        FROM dbo.SubBatchClientMapping sbcm
        INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
        INNER JOIN dbo.SubBatchDetails sbd ON sbcm.SubBatchDetailsId = sbd.SubBatchDetailsId
        INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
        INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
        LEFT JOIN dbo.ClientPaymentStatus cps ON sbcm.Status = cps.ClientPaymentStatusId
        WHERE (@Status IS NULL OR sbcm.Status = @Status)
        AND (@SearchTerm IS NULL OR 
             c.ClientName LIKE '%' + @SearchTerm + '%' OR 
             c.ClientCode LIKE '%' + @SearchTerm + '%' OR
             c.Email LIKE '%' + @SearchTerm + '%' OR
             b.BatchName LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        SubBatchClientMappingId,
        SubBatchDetailsId,
        ClientId,
        Status,
        Amount,
        ClientCode,
        ClientName,
        Email,
        Phone,
        SubBatchName,
        SubBatchDescription,
        DetailsName,
        BatchName,
        PaymentStatusName,
        CreatedDate,
        CreatedBy,
        ModifiedDate,
        ModifiedBy
    FROM FilteredPayments
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.SubBatchClientMapping sbcm
    INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
    INNER JOIN dbo.SubBatchDetails sbd ON sbcm.SubBatchDetailsId = sbd.SubBatchDetailsId
    INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE (@Status IS NULL OR sbcm.Status = @Status)
    AND (@SearchTerm IS NULL OR 
         c.ClientName LIKE '%' + @SearchTerm + '%' OR 
         c.ClientCode LIKE '%' + @SearchTerm + '%' OR
         c.Email LIKE '%' + @SearchTerm + '%' OR
         b.BatchName LIKE '%' + @SearchTerm + '%');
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
    
    SELECT 
        sbcm.SubBatchClientMappingId,
        sbcm.SubBatchDetailsId,
        sbcm.ClientId,
        sbcm.Status,
        sbcm.Amount,
        c.ClientCode,
        c.ClientName,
        c.Email,
        c.Phone,
        sbd.SubBatchName,
        sbd.SubBatchDescription,
        bd.DetailsName,
        b.BatchName,
        cps.StatusName AS PaymentStatusName,
        sbcm.CreatedDate,
        sbcm.CreatedBy,
        sbcm.ModifiedDate,
        sbcm.ModifiedBy
    FROM dbo.SubBatchClientMapping sbcm
    INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
    INNER JOIN dbo.SubBatchDetails sbd ON sbcm.SubBatchDetailsId = sbd.SubBatchDetailsId
    INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    LEFT JOIN dbo.ClientPaymentStatus cps ON sbcm.Status = cps.ClientPaymentStatusId
    WHERE sbcm.SubBatchDetailsId IN (
        SELECT SubBatchDetailsId 
        FROM dbo.SubBatchDetails 
        WHERE SubBatchDetailsId = @FileOperationId -- Assuming relationship
    );
END;
