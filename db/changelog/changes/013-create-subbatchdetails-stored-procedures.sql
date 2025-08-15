--liquibase formatted sql

--changeset kabinator:013-create-subbatchdetails-stored-procedures
--comment Create SubBatchDetails stored procedures

-- GetSubBatchDetails Stored Procedure
CREATE PROCEDURE dbo.GetSubBatchDetails
    @SubBatchDetailId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @SubBatchDetailId IS NULL
        SELECT * FROM dbo.SubBatchDetails;
    ELSE
        SELECT * FROM dbo.SubBatchDetails WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO

-- InsertSubBatchDetails Stored Procedure
CREATE PROCEDURE dbo.InsertSubBatchDetails
    @BatchDetailId INT,
    @BatchStatusId INT,
    @NoOfFD INT,
    @Amount DECIMAL(18,2),
    @VPPAmount DECIMAL(18,2),
    @NCLTAmount DECIMAL(18,2),
    @ErrorDetails NVARCHAR(MAX),
    @Comments NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.SubBatchDetails
        (BatchDetailId, BatchStatusId, NoOfFD, Amount, VPPAmount, NCLTAmount, ErrorDetails, Comments)
    VALUES
        (@BatchDetailId, @BatchStatusId, @NoOfFD, @Amount, @VPPAmount, @NCLTAmount, @ErrorDetails, @Comments);
END
GO

-- UpdateSubBatchDetails Stored Procedure
CREATE PROCEDURE dbo.UpdateSubBatchDetails
    @SubBatchDetailId INT,
    @BatchDetailId INT,
    @BatchStatusId INT,
    @NoOfFD INT,
    @Amount DECIMAL(18,2),
    @VPPAmount DECIMAL(18,2),
    @NCLTAmount DECIMAL(18,2),
    @ErrorDetails NVARCHAR(MAX),
    @Comments NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.SubBatchDetails
    SET BatchDetailId = @BatchDetailId,
        BatchStatusId = @BatchStatusId,
        NoOfFD = @NoOfFD,
        Amount = @Amount,
        VPPAmount = @VPPAmount,
        NCLTAmount = @NCLTAmount,
        ErrorDetails = @ErrorDetails,
        Comments = @Comments
    WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO

-- DeleteSubBatchDetails Stored Procedure
CREATE PROCEDURE dbo.DeleteSubBatchDetails
    @SubBatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.SubBatchDetails WHERE SubBatchDetailId = @SubBatchDetailId;
END
GO
