--liquibase formatted sql

--changeset kabinator:022-remove-uploadedfiledata-column
--comment Remove UploadedFileData column from FileOperation table and update related stored procedures

-- Remove UploadedFileData column from FileOperation table
ALTER TABLE dbo.FileOperation
DROP COLUMN UploadedFileData;

-- Update GetFileOperationBySubBatchDetailsId stored procedure
IF OBJECT_ID('dbo.GetFileOperationBySubBatchDetailsId', 'P') IS NOT NULL
    DROP PROCEDURE dbo.GetFileOperationBySubBatchDetailsId
GO
CREATE PROCEDURE dbo.GetFileOperationBySubBatchDetailsId
    @SubBatchDetailId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        fo.FileOperationId,
		fo.Type,
        fo.DownloadFileName,		
        fo.FileOperationStatusId,
        fos.[Name] AS StatusName,
        fo.SubBatchDetailId,
        fo.UploadedFileName,
        fo.UploadedDate,
        fo.DownloadedDate,
        fo.CreatedDate,
        fo.CreatedBy,
        fo.UpdatedDate,
        fo.UpdatedBy,
        fo.Comment
    FROM FileOperation fo
    INNER JOIN FileOperationStatus fos ON fo.FileOperationStatusId = fos.FileOperationStatusId
    WHERE fo.SubBatchDetailId = @SubBatchDetailId;
END
GO

-- Update UpdateFileOperation stored procedure
IF OBJECT_ID('dbo.UpdateFileOperation', 'P') IS NOT NULL
    DROP PROCEDURE dbo.UpdateFileOperation
GO
CREATE PROCEDURE dbo.UpdateFileOperation
    @FileOperationId INT,
    @FileOperationStatusId INT = NULL,
    @UploadedFileName NVARCHAR(255) = NULL,
    @UploadedDate DATETIME = NULL,
    @DownloadedDate DATETIME = NULL,
    @UpdatedDate DATETIME = NULL,
    @UpdatedBy NVARCHAR(100) = NULL,
    @Comment NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE FileOperation
    SET 
        FileOperationStatusId = ISNULL(@FileOperationStatusId, FileOperationStatusId),
        UploadedFileName = ISNULL(@UploadedFileName, UploadedFileName),
        UploadedDate= ISNULL(@UploadedDate, UploadedDate),
        DownloadedDate= ISNULL(@DownloadedDate, DownloadedDate),
        UpdatedDate= ISNULL(@UpdatedDate, UpdatedDate),
        UpdatedBy = ISNULL(@UpdatedBy, UpdatedBy),
        Comment = ISNULL(@Comment, Comment)
    WHERE FileOperationId = @FileOperationId;
END
GO
