--liquibase formatted sql

--changeset account:008-create-batch-stored-procedures
--comment Create Batch and BatchStatus stored procedures

-- Insert Batch stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertBatch
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Batch (
            BatchName
        )
        VALUES (
            @BatchName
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
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Batch SET
            BatchName = @BatchName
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
        BatchId, BatchName, CreatedDate
    FROM dbo.Batch
    WHERE BatchId = @BatchId;
END;

-- Get all Batches stored procedure
CREATE OR ALTER PROCEDURE dbo.GetBatches
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        BatchId, BatchName, CreatedDate
    FROM dbo.Batch
    ORDER BY CreatedDate DESC;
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
    @StatusName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.BatchStatus (
            StatusName
        )
        VALUES (
            @StatusName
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
        BatchStatusId, StatusName, CreatedDate, ModifiedDate
    FROM dbo.BatchStatus
    ORDER BY StatusName;
END;
