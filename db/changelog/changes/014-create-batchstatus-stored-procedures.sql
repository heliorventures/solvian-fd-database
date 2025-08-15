--liquibase formatted sql

--changeset kabinator:014-create-batchstatus-stored-procedures
--comment Create BatchStatus stored procedures

-- GetBatchStatus Stored Procedure
CREATE PROCEDURE dbo.GetBatchStatus
    @BatchStatusId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @BatchStatusId IS NULL
        SELECT * FROM dbo.BatchStatus;
    ELSE
        SELECT * FROM dbo.BatchStatus WHERE BatchStatusId = @BatchStatusId;
END
GO

-- InsertBatchStatus Stored Procedure
CREATE PROCEDURE dbo.InsertBatchStatus
    @StatusName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.BatchStatus (StatusName)
    VALUES (@StatusName);
END
GO

-- UpdateBatchStatus Stored Procedure
CREATE PROCEDURE dbo.UpdateBatchStatus
    @BatchStatusId INT,
    @StatusName NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.BatchStatus
    SET StatusName = @StatusName,
        ModifiedDate = GETDATE()
    WHERE BatchStatusId = @BatchStatusId;
END
GO

-- DeleteBatchStatus Stored Procedure
CREATE PROCEDURE dbo.DeleteBatchStatus
    @BatchStatusId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.BatchStatus
    WHERE BatchStatusId = @BatchStatusId;
END
GO
