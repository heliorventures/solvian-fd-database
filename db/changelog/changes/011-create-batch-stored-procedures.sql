--liquibase formatted sql

--changeset kabinator:011-create-batch-stored-procedures
--comment Create Batch stored procedures

-- GetBatch Stored Procedure
CREATE PROCEDURE dbo.GetBatch
    @BatchId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchId IS NULL
        SELECT * FROM dbo.Batch;
    ELSE
        SELECT * FROM dbo.Batch WHERE BatchId = @BatchId;
END
GO

-- InsertBatch Stored Procedure
CREATE PROCEDURE dbo.InsertBatch
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Batch (BatchName)
    VALUES (@BatchName);
END
GO

-- UpdateBatch Stored Procedure
CREATE PROCEDURE dbo.UpdateBatch
    @BatchId INT,
    @BatchName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Batch
    SET BatchName = @BatchName
    WHERE BatchId = @BatchId;
END
GO

-- DeleteBatch Stored Procedure
CREATE PROCEDURE dbo.DeleteBatch
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.Batch WHERE BatchId = @BatchId;
END
GO
