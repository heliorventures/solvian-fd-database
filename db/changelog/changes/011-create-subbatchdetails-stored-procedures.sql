--liquibase formatted sql

--changeset account:011-create-subbatchdetails-stored-procedures
--comment Create SubBatchDetails stored procedures for CRUD operations

-- Insert SubBatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertSubBatchDetails
    @SubBatchName NVARCHAR(100),
    @BatchDetailId INT,
    @BatchStatusId INT,
    @NoOfFD INT = NULL,
    @Amount DECIMAL(18,2) = NULL,
    @VPPAmount DECIMAL(18,2) = NULL,
    @NCLTAmount DECIMAL(18,2) = NULL,
    @BankType NVARCHAR(50) = NULL,
    @ErrorDetails NVARCHAR(MAX) = NULL,
    @Comments NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.SubBatchDetails (
            SubBatchName, BatchDetailId, BatchStatusId, NoOfFD, Amount, VPPAmount, NCLTAmount, BankType, ErrorDetails, Comments
        )
        VALUES (
            @SubBatchName, @BatchDetailId, @BatchStatusId, @NoOfFD, @Amount, @VPPAmount, @NCLTAmount, @BankType, @ErrorDetails, @Comments
        );
        
        SELECT SCOPE_IDENTITY() AS SubBatchDetailId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update SubBatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateSubBatchDetails
    @SubBatchDetailsId INT,
    @BatchDetailsId INT,
    @SubBatchName NVARCHAR(100),
    @SubBatchDescription NVARCHAR(500) = NULL,
    @Amount DECIMAL(18,2) = NULL,
    @Status NVARCHAR(50) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.SubBatchDetails SET
            BatchDetailsId = @BatchDetailsId,
            SubBatchName = @SubBatchName,
            SubBatchDescription = @SubBatchDescription,
            Amount = @Amount,
            Status = @Status,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE SubBatchDetailsId = @SubBatchDetailsId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get SubBatchDetails by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetSubBatchDetails
    @SubBatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        sbd.SubBatchDetailId, sbd.SubBatchName, sbd.BatchDetailId, sbd.BatchStatusId,
        sbd.NoOfFD, sbd.Amount, sbd.VPPAmount, sbd.NCLTAmount, sbd.BankType,
        sbd.ErrorDetails, sbd.Comments, sbd.CreatedDate,
        bd.Name AS BatchDetailName, bd.Year, bd.Month,
        b.BatchName,
        bs.StatusName
    FROM dbo.SubBatchDetails sbd
    INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailId = bd.BatchDetailId
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    INNER JOIN dbo.BatchStatus bs ON sbd.BatchStatusId = bs.BatchStatusId
    WHERE sbd.SubBatchDetailId = @SubBatchDetailId;
END;

-- Get SubBatchDetails by BatchDetails ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetSubBatchDetailsByBatchDetailsId
    @BatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        sbd.SubBatchDetailsId, sbd.BatchDetailsId, sbd.SubBatchName, sbd.SubBatchDescription, 
        sbd.Amount, sbd.Status,
        bd.DetailsName, bd.DetailsDescription,
        b.BatchName, b.BatchDescription,
        sbd.CreatedDate, sbd.CreatedBy, sbd.ModifiedDate, sbd.ModifiedBy
    FROM dbo.SubBatchDetails sbd
    INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE sbd.BatchDetailsId = @BatchDetailsId
    ORDER BY sbd.CreatedDate;
END;

-- Get SubBatchDetails with pagination stored procedure
CREATE OR ALTER PROCEDURE dbo.GetSubBatchDetailsByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'SubBatchName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @BatchDetailsId INT = NULL,
    @Status NVARCHAR(50) = NULL,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredSubBatchDetails AS (
        SELECT 
            sbd.SubBatchDetailsId, sbd.BatchDetailsId, sbd.SubBatchName, sbd.SubBatchDescription, 
            sbd.Amount, sbd.Status,
            bd.DetailsName, bd.DetailsDescription,
            b.BatchName, b.BatchDescription,
            sbd.CreatedDate, sbd.CreatedBy, sbd.ModifiedDate, sbd.ModifiedBy,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'SubBatchName' AND @SortDirection = 'ASC' THEN sbd.SubBatchName END ASC,
                    CASE WHEN @SortColumn = 'SubBatchName' AND @SortDirection = 'DESC' THEN sbd.SubBatchName END DESC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'ASC' THEN sbd.Status END ASC,
                    CASE WHEN @SortColumn = 'Status' AND @SortDirection = 'DESC' THEN sbd.Status END DESC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'ASC' THEN sbd.Amount END ASC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'DESC' THEN sbd.Amount END DESC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN sbd.CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN sbd.CreatedDate END DESC
            ) AS RowNum
        FROM dbo.SubBatchDetails sbd
        INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
        INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
        WHERE (@BatchDetailsId IS NULL OR sbd.BatchDetailsId = @BatchDetailsId)
        AND (@Status IS NULL OR sbd.Status = @Status)
        AND (@SearchTerm IS NULL OR 
             sbd.SubBatchName LIKE '%' + @SearchTerm + '%' OR 
             sbd.SubBatchDescription LIKE '%' + @SearchTerm + '%' OR
             bd.DetailsName LIKE '%' + @SearchTerm + '%' OR
             b.BatchName LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        SubBatchDetailsId, BatchDetailsId, SubBatchName, SubBatchDescription, 
        Amount, Status,
        DetailsName, DetailsDescription,
        BatchName, BatchDescription,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM FilteredSubBatchDetails
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.SubBatchDetails sbd
    INNER JOIN dbo.BatchDetails bd ON sbd.BatchDetailsId = bd.BatchDetailsId
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE (@BatchDetailsId IS NULL OR sbd.BatchDetailsId = @BatchDetailsId)
    AND (@Status IS NULL OR sbd.Status = @Status)
    AND (@SearchTerm IS NULL OR 
         sbd.SubBatchName LIKE '%' + @SearchTerm + '%' OR 
         sbd.SubBatchDescription LIKE '%' + @SearchTerm + '%' OR
         bd.DetailsName LIKE '%' + @SearchTerm + '%' OR
         b.BatchName LIKE '%' + @SearchTerm + '%');
END;

-- Delete SubBatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteSubBatchDetails
    @SubBatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.SubBatchDetails WHERE SubBatchDetailId = @SubBatchDetailId;
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
