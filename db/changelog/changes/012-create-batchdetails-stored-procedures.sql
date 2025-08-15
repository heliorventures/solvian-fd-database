--liquibase formatted sql

--changeset kabinator:012-create-batchdetails-stored-procedures
--comment Create BatchDetails stored procedures

-- GetBatchDetails Stored Procedure
CREATE PROCEDURE dbo.GetBatchDetails
    @BatchDetailId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchDetailId IS NULL
        SELECT * FROM dbo.BatchDetails;
    ELSE
        SELECT * FROM dbo.BatchDetails WHERE BatchDetailId = @BatchDetailId;
END
GO

-- InsertBatchDetails Stored Procedure
CREATE PROCEDURE dbo.InsertBatchDetails
    @BatchId INT,
    @Year INT,
    @Month INT,
    @Name NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BatchDetails (BatchId, Year, Month, Name)
    VALUES (@BatchId, @Year, @Month, @Name);
END
GO

-- UpdateBatchDetails Stored Procedure
CREATE PROCEDURE dbo.UpdateBatchDetails
    @BatchDetailId INT,
    @BatchId INT,
    @Year INT,
    @Month INT,
    @Name NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.BatchDetails
    SET BatchId = @BatchId,
        Year = @Year,
        Month = @Month,
        Name = @Name
    WHERE BatchDetailId = @BatchDetailId;
END
GO

-- DeleteBatchDetails Stored Procedure
CREATE PROCEDURE dbo.DeleteBatchDetails
    @BatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.BatchDetails WHERE BatchDetailId = @BatchDetailId;
END
GO
