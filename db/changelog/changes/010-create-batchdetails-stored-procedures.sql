--liquibase formatted sql

--changeset account:010-create-batchdetails-stored-procedures
--comment Create BatchDetails stored procedures for CRUD operations

-- Insert BatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertBatchDetails
    @BatchId INT,
    @Year INT = NULL,
    @Month INT = NULL,
    @Name NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.BatchDetails (
            BatchId, Year, Month, Name
        )
        VALUES (
            @BatchId, @Year, @Month, @Name
        );
        
        SELECT SCOPE_IDENTITY() AS BatchDetailId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update BatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateBatchDetails
    @BatchDetailId INT,
    @BatchId INT,
    @Year INT = NULL,
    @Month INT = NULL,
    @Name NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.BatchDetails SET
            BatchId = @BatchId,
            Year = @Year,
            Month = @Month,
            Name = @Name
        WHERE BatchDetailId = @BatchDetailId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get BatchDetails by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatchDetails
    @BatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        bd.BatchDetailId, bd.BatchId, bd.Year, bd.Month, bd.Name, bd.IsActive,
        b.BatchName,
        bd.CreatedDate
    FROM dbo.BatchDetails bd
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE bd.BatchDetailId = @BatchDetailId;
END;

-- Get BatchDetails by Batch ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatchDetailsByBatchId
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        bd.BatchDetailId, bd.BatchId, bd.Year, bd.Month, bd.Name, bd.IsActive,
        b.BatchName,
        bd.CreatedDate
    FROM dbo.BatchDetails bd
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE bd.BatchId = @BatchId
    ORDER BY bd.CreatedDate;
END;

-- Get BatchDetails with pagination stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatchDetailsByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'DetailsName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @BatchId INT = NULL,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredBatchDetails AS (
        SELECT 
            bd.BatchDetailsId, bd.BatchId, bd.DetailsName, bd.DetailsDescription, bd.Amount,
            b.BatchName, b.BatchDescription,
            bd.CreatedDate, bd.CreatedBy, bd.ModifiedDate, bd.ModifiedBy,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'DetailsName' AND @SortDirection = 'ASC' THEN bd.DetailsName END ASC,
                    CASE WHEN @SortColumn = 'DetailsName' AND @SortDirection = 'DESC' THEN bd.DetailsName END DESC,
                    CASE WHEN @SortColumn = 'BatchName' AND @SortDirection = 'ASC' THEN b.BatchName END ASC,
                    CASE WHEN @SortColumn = 'BatchName' AND @SortDirection = 'DESC' THEN b.BatchName END DESC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'ASC' THEN bd.Amount END ASC,
                    CASE WHEN @SortColumn = 'Amount' AND @SortDirection = 'DESC' THEN bd.Amount END DESC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN bd.CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN bd.CreatedDate END DESC
            ) AS RowNum
        FROM dbo.BatchDetails bd
        INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
        WHERE (@BatchId IS NULL OR bd.BatchId = @BatchId)
        AND (@SearchTerm IS NULL OR 
             bd.DetailsName LIKE '%' + @SearchTerm + '%' OR 
             bd.DetailsDescription LIKE '%' + @SearchTerm + '%' OR
             b.BatchName LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        BatchDetailsId, BatchId, DetailsName, DetailsDescription, Amount,
        BatchName, BatchDescription,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM FilteredBatchDetails
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.BatchDetails bd
    INNER JOIN dbo.Batch b ON bd.BatchId = b.BatchId
    WHERE (@BatchId IS NULL OR bd.BatchId = @BatchId)
    AND (@SearchTerm IS NULL OR 
         bd.DetailsName LIKE '%' + @SearchTerm + '%' OR 
         bd.DetailsDescription LIKE '%' + @SearchTerm + '%' OR
         b.BatchName LIKE '%' + @SearchTerm + '%');
END;

-- Delete BatchDetails stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteBatchDetails
    @BatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.BatchDetails WHERE BatchDetailId = @BatchDetailId;
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
