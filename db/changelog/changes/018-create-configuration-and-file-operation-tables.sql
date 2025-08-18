--liquibase formatted sql

--changeset kabinator:018-create-configuration-and-file-operation-tables
--comment Create Configuration, FileOperationStatus, FileOperation tables and related stored procedures

-- Create Configuration Table
CREATE TABLE Configuration (
    ConfigurationId INT IDENTITY(1,1) PRIMARY KEY,
    [Key] NVARCHAR(100) NOT NULL UNIQUE,
    [Value] NVARCHAR(MAX) NULL,
    CreatedDate DATETIME NOT NULL DEFAULT(GETDATE()),
    CreatedBy NVARCHAR(100) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(100) NULL
);

-- Insert initial configuration data
INSERT INTO Configuration([Key],[Value],CreatedBy)
VALUES('IsNCLT','0','SYSTEM'),('BATCHSIZE','10','SYSTEM'),('VPP_ACCOUNTNO','60503231622','SYSTEM'),('NCLT_ACCOUNTNO','11111','SYSTEM');

-- Create FileOperationStatus Table
CREATE TABLE FileOperationStatus (
    FileOperationStatusId INT IDENTITY(1,1) PRIMARY KEY,
    [Name] NVARCHAR(50) NOT NULL UNIQUE
);

-- Insert Default Status Values
INSERT INTO FileOperationStatus ([Name])
VALUES 
('Ready To Download'),
('Downloaded'),
('Uploaded'),
('Failed');

-- Create FileOperation Table
CREATE TABLE FileOperation (
    FileOperationId INT IDENTITY(1,1) PRIMARY KEY,
	Type NVARCHAR(50) NOT NULL,
    DownloadFileName NVARCHAR(255) NOT NULL,	
    FileOperationStatusId INT NOT NULL,
    SubBatchDetailId INT NOT NULL,
    UploadedFileName NVARCHAR(255) NULL,
    UploadedFileData VARBINARY(MAX) NULL,
    UploadedDate DATETIME NULL,
    DownloadedDate DATETIME NULL,
    Comment NVARCHAR(MAX) NULL,
	CreatedDate DATETIME NOT NULL DEFAULT(GETDATE()),
    CreatedBy NVARCHAR(100) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(100) NULL,
    
    -- Foreign Key Constraints
    CONSTRAINT FK_FileOperation_FileStatus FOREIGN KEY (FileOperationStatusId) REFERENCES FileOperationStatus(FileOperationStatusId),
    CONSTRAINT FK_FileOperation_SubBatchDetail FOREIGN KEY (SubBatchDetailId) REFERENCES SubBatchDetails(SubBatchDetailId)
);

-- Create GetFileOperationBySubBatchDetailsId stored procedure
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
        fo.UploadedFileData,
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
END;

-- Create UpdateFileOperation stored procedure
CREATE PROCEDURE dbo.UpdateFileOperation
    @FileOperationId INT,
    @FileOperationStatusId INT = NULL,
    @UploadedFileName NVARCHAR(255) = NULL,
    @UploadedFileData VARBINARY(MAX) = NULL,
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
        UploadedFileData = ISNULL(@UploadedFileData, UploadedFileData),
        UploadedDate= ISNULL(@UploadedDate, UploadedDate),
        DownloadedDate= ISNULL(@DownloadedDate, DownloadedDate),
        UpdatedDate= ISNULL(@UpdatedDate, UpdatedDate),
        UpdatedBy = ISNULL(@UpdatedBy, UpdatedBy),
        Comment = ISNULL(@Comment, Comment)
    WHERE FileOperationId = @FileOperationId;
END;

-- Create OperationDownloadData stored procedure
CREATE PROCEDURE dbo.OperationDownloadData
    @SubBatchDetailId INT,
    @type NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    -----------------------------------------------------
    -- Temp table structure
    -----------------------------------------------------
    CREATE TABLE #PaymentTemp (
        DebitAccountNo      NVARCHAR(50)    NOT NULL,
        ModeOfPayment       NVARCHAR(50)    NULL,
        BenfAccountNo       NVARCHAR(50)    NULL,
        BenfName            NVARCHAR(200)   NULL,
        Amount              DECIMAL(18,2)   NOT NULL,
        BenfAdd1            NVARCHAR(200)   NULL,
        BenfAdd2            NVARCHAR(200)   NULL,
        BenfAdd3            NVARCHAR(200)   NULL,
        BenfPinCode         NVARCHAR(20)    NULL,
        BenfMobileNo        NVARCHAR(20)    NULL,
        BenfEmailID         NVARCHAR(150)   NULL,
        DDPayableAt         NVARCHAR(150)   NULL,
        BenfIFSC            NVARCHAR(20)    NULL,
        BranchName          NVARCHAR(150)   NULL,
        BankName            NVARCHAR(150)   NULL,
        BenfAccountType     NVARCHAR(50)    NULL,
        Narration1          NVARCHAR(200)   NULL,
        Narration2          NVARCHAR(200)   NULL,
        PaymentRefNo        NVARCHAR(100)   NULL
    );

    -----------------------------------------------------
    -- Get Debit Account No from Configuration
    -----------------------------------------------------
    DECLARE @DebitAccountNumber NVARCHAR(100);
    SELECT @DebitAccountNumber = [Value] 
    FROM Configuration 
    WHERE [Key] = @type + '_ACCOUNTNO';

    -----------------------------------------------------
    -- Insert into temp table
    -----------------------------------------------------
    IF @type = 'VPP'
    BEGIN
        INSERT INTO #PaymentTemp
        (
            DebitAccountNo, ModeOfPayment, BenfAccountNo, BenfName, Amount,
            BenfAdd1, BenfAdd2, BenfAdd3, BenfPinCode, BenfMobileNo, BenfEmailID,
            DDPayableAt, BenfIFSC, BranchName, BankName, BenfAccountType,
            Narration1, Narration2, PaymentRefNo
        )
        SELECT 
            @DebitAccountNumber,
            'N',
            c.BeneficiaryAccountNo,
            c.BeneficiaryName,
            sbcm.VPPAmount,
            c.Address,
            NULL,NULL,NULL,NULL,NULL,NULL,
            c.IFSCCode,
            c.BankBranch,
            c.BankName,
            'SB',
            'To Clear Liabilities',
            NULL,
            NULL
        FROM dbo.SubBatchDetails sbd
        INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
        WHERE sbd.SubBatchDetailId = @SubBatchDetailId;
    END

    IF @type = 'NCLT'
    BEGIN
        INSERT INTO #PaymentTemp
        (
            DebitAccountNo, ModeOfPayment, BenfAccountNo, BenfName, Amount,
            BenfAdd1, BenfAdd2, BenfAdd3, BenfPinCode, BenfMobileNo, BenfEmailID,
            DDPayableAt, BenfIFSC, BranchName, BankName, BenfAccountType,
            Narration1, Narration2, PaymentRefNo
        )
        SELECT 
            @DebitAccountNumber,
            'N',
            c.BeneficiaryAccountNo,
            c.BeneficiaryName,
            sbcm.NCLTAmount,
            c.Address,
            NULL,NULL,NULL,NULL,NULL,NULL,
            c.IFSCCode,
            c.BankBranch,
            c.BankName,
            'SB',
            'To Clear Liabilities',
            NULL,
            NULL
        FROM dbo.SubBatchDetails sbd
        INNER JOIN dbo.SubBatchClientMapping sbcm ON sbd.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN dbo.Client c ON sbcm.ClientId = c.ClientId
        WHERE sbd.SubBatchDetailId = @SubBatchDetailId;
    END

    -----------------------------------------------------
    -- Final output
    -----------------------------------------------------
    SELECT * FROM #PaymentTemp;

END;
