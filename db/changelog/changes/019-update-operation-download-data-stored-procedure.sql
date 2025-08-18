-- Update OperationDownloadData stored procedure
-- Changeset: 019-update-operation-download-data-stored-procedure

-- Drop the existing stored procedure
DROP PROCEDURE IF EXISTS [dbo].[OperationDownloadData];

-- Create the updated stored procedure
CREATE PROCEDURE [dbo].[OperationDownloadData]
   @FileOperationId INT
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
    -- Insert into temp table
    -----------------------------------------------------    
        INSERT INTO #PaymentTemp
        (
            DebitAccountNo, ModeOfPayment, BenfAccountNo, BenfName, Amount,
            BenfAdd1, BenfAdd2, BenfAdd3, BenfPinCode, BenfMobileNo, BenfEmailID,
            DDPayableAt, BenfIFSC, BranchName, BankName, BenfAccountType,
            Narration1, Narration2, PaymentRefNo
        )
        SELECT 
            co.[Value],
            'N',
            c.BeneficiaryAccountNo,
            c.BeneficiaryName,
            CASE WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount ELSE sbcm.NCLTAmount END,
            c.Address,
            NULL,NULL,NULL,NULL,NULL,NULL,
            c.IFSCCode,
            c.BankBranch,
            c.BankName,
            'SB',
            'To Clear Liabilities',
            NULL,
            NULL
        FROM dbo.[FileOperation] as fo
        INNER JOIN dbo.SubBatchDetails sbd
            ON sbd.SubBatchDetailId = fo.SubBatchDetailId
        INNER JOIN dbo.SubBatchClientMapping sbcm 
            ON sbd.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN dbo.Client c
            ON sbcm.ClientId = c.ClientId
        INNER JOIN Configuration as co
            ON co.[Key] = fo.Type + '_ACCOUNTNO'  
        WHERE fo.FileOperationId = @FileOperationId;
   
   -----------------------------------------------------
    -- Final output
    -----------------------------------------------------
    SELECT * FROM #PaymentTemp;

END;
