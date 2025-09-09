--liquibase formatted sql

--changeset account:008-create-batch-stored-procedures
--comment Create Batch and BatchStatus stored procedures

-- Insert Batch stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertBatch
    @BatchName NVARCHAR(100),
    @BatchDescription NVARCHAR(500) = NULL,
    @BatchStatusId INT,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Batch (
            BatchName, BatchDescription, BatchStatusId, CreatedBy
        )
        VALUES (
            @BatchName, @BatchDescription, @BatchStatusId, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS BatchId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Batch stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateBatch
    @BatchId INT,
    @BatchName NVARCHAR(100),
    @BatchDescription NVARCHAR(500) = NULL,
    @BatchStatusId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Batch SET
            BatchName = @BatchName,
            BatchDescription = @BatchDescription,
            BatchStatusId = @BatchStatusId,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE BatchId = @BatchId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get Batch by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        b.BatchId, b.BatchName, b.BatchDescription, b.BatchStatusId,
        bs.StatusName, bs.Description AS StatusDescription,
        b.CreatedDate, b.CreatedBy, b.ModifiedDate, b.ModifiedBy
    FROM dbo.Batch b
    INNER JOIN dbo.BatchStatus bs ON b.BatchStatusId = bs.BatchStatusId
    WHERE b.BatchId = @BatchId;
END;

-- Get all Batches stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatches
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        b.BatchId, b.BatchName, b.BatchDescription, b.BatchStatusId,
        bs.StatusName, bs.Description AS StatusDescription,
        b.CreatedDate, b.CreatedBy, b.ModifiedDate, b.ModifiedBy
    FROM dbo.Batch b
    INNER JOIN dbo.BatchStatus bs ON b.BatchStatusId = bs.BatchStatusId
    ORDER BY b.CreatedDate DESC;
END;

-- Delete Batch stored procedure
CREATE OR ALTER PROCEDURE dbo.DeleteBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DELETE FROM dbo.Batch WHERE BatchId = @BatchId;
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Insert BatchStatus stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertBatchStatus
    @StatusName NVARCHAR(50),
    @Description NVARCHAR(200) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.BatchStatus (
            StatusName, Description, CreatedBy
        )
        VALUES (
            @StatusName, @Description, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS BatchStatusId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get BatchStatus stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatchStatus
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        BatchStatusId, StatusName, Description, IsActive,
        CreatedDate, CreatedBy, ModifiedDate, ModifiedBy
    FROM dbo.BatchStatus
    WHERE IsActive = 1
    ORDER BY StatusName;
END;
