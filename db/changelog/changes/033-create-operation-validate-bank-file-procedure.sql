--liquibase formatted sql

--changeset kabinator:030-create-operation-validate-bank-file-procedure
--comment Create OperationValidateBankFile stored procedure for bank file validation and payment status updates

-- Create stored procedure to validate bank file and update payment statuses
IF OBJECT_ID('[dbo].[OperationValidateBankFile]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[OperationValidateBankFile]
GO

CREATE OR ALTER PROCEDURE [dbo].[OperationValidateBankFile]
    @FileOperationId INT,
    @UpdatedBy NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY

        DECLARE @fileName NVARCHAR(300);
        DECLARE @filePath NVARCHAR(500);
        DECLARE @sql NVARCHAR(MAX);

        -- Get uploaded file name
        SELECT @fileName = UploadedFileName 
        FROM [Account].[dbo].[FileOperation] 
        WHERE FileOperationId = @FileOperationId;

        SET @filePath = 'C:\Data\' + @fileName;

        -- Step 1: Temp table for raw data
        IF OBJECT_ID('tempdb..#TempExcelRaw') IS NOT NULL
            DROP TABLE #TempExcelRaw;

        CREATE TABLE #TempExcelRaw (
            [Date] NVARCHAR(200),
            [Type] NVARCHAR(200),
            [Particulars] NVARCHAR(MAX),
            [ChequeReferenceNo] NVARCHAR(200),
            [Debit] NVARCHAR(200),
            [Credit] NVARCHAR(200),
            [Balance] NVARCHAR(200),
            [Channel] NVARCHAR(200)
        );

        -- Step 2: Bulk insert raw CSV
        SET @sql = '
        BULK INSERT #TempExcelRaw
        FROM ''' + @filePath + '''
        WITH (
            FIELDTERMINATOR = '','',
            ROWTERMINATOR = ''0x0a'',
            FIRSTROW = 2,
            CODEPAGE = ''65001'',
            TABLOCK
        );';

        EXEC sp_executesql @sql;

        -- Step 3: Clean & convert into proper types
        IF OBJECT_ID('tempdb..#TempExcelData') IS NOT NULL
            DROP TABLE #TempExcelData;

        SELECT
            TRY_CAST([Date] AS DATE) AS [Date],
            [Type],
            LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([Particulars], CHAR(160), ' '),CHAR(9), ' '),CHAR(13), ' '),CHAR(10), ' '),'"', ''))) as [Particulars],
            [ChequeReferenceNo],
            TRY_CAST(REPLACE([Debit], ',', '') AS DECIMAL(18,2)) AS Debit,
            TRY_CAST(REPLACE([Credit], ',', '') AS DECIMAL(18,2)) AS Credit,
            TRY_CAST(REPLACE([Balance], ',', '') AS DECIMAL(18,2)) AS Balance,
            [Channel]
        INTO #TempExcelData
        FROM #TempExcelRaw;

        -- Step 4: Build payment requested list
        IF OBJECT_ID('tempdb..#PaymentRequested') IS NOT NULL
            DROP TABLE #PaymentRequested;

        SELECT 
            sbcm.SubBatchClientMappingId,
            ISNULL(c.CompanyName, '') + ISNULL(c.FDNumber, '') AS Title,
            c.ClientName,
            c.BankName,
            c.AccountNumber,
            c.IFSCCode,
            CASE 
                WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount 
                ELSE sbcm.NCLTAmount 
            END AS Amount,
            ISNULL(cps.StatusName, 'Pending') AS [Status]
        INTO #PaymentRequested
        FROM [dbo].[FileOperation] fo
        INNER JOIN [dbo].[SubBatchClientMapping] sbcm ON fo.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN [dbo].[Client] c ON sbcm.ClientId = c.ClientId
        LEFT JOIN [dbo].[ClientPaymentStatus] cps ON sbcm.StatusId = cps.ClientPaymentStatusId
        WHERE fo.FileOperationId = @FileOperationId
        ORDER BY c.ClientName;

        ------------------------------------------------
        -- ✅ Update successful Bank of Maharashtra
        ------------------------------------------------
        UPDATE sbcm
        SET sbcm.StatusId = 5,            
            sbcm.UpdatedDate = GETDATE()
        FROM [dbo].[SubBatchClientMapping] sbcm
        JOIN #PaymentRequested p ON sbcm.SubBatchClientMappingId = p.SubBatchClientMappingId
        WHERE p.BankName = 'BANK OF MAHARASHTRA'
          AND EXISTS (
              SELECT 1
              FROM #TempExcelData b
              WHERE b.Type IS NULL
                AND b.Particulars LIKE '%' + LTRIM(RTRIM(p.AccountNumber)) + '%'
                AND b.Particulars LIKE '%' + LTRIM(RTRIM(p.ClientName)) + '%'
                AND b.Debit = CAST(p.Amount AS DECIMAL(18,2))
              GROUP BY b.Particulars, b.Debit
              HAVING COUNT(*) = 1
          );

        ------------------------------------------------
        -- ✅ Update successful NEFT payments
        ------------------------------------------------
        UPDATE sbcm
        SET sbcm.StatusId = 5,            
            sbcm.UpdatedDate = GETDATE()
        FROM [dbo].[SubBatchClientMapping] sbcm
        JOIN #PaymentRequested p ON sbcm.SubBatchClientMappingId = p.SubBatchClientMappingId
        WHERE p.BankName <> 'BANK OF MAHARASHTRA'
          AND EXISTS (
              SELECT 1
              FROM #TempExcelData b
              WHERE b.Type = 'NEFT'
                AND b.Particulars LIKE '%' + LTRIM(RTRIM(p.ClientName)) + '%'
                AND b.Particulars LIKE '%' + LTRIM(RTRIM(p.IFSCCode)) + '%'
                AND b.Debit = CAST(p.Amount AS DECIMAL(18,2))
              GROUP BY b.Particulars, b.Debit
              HAVING COUNT(*) = 1
          );

        ------------------------------------------------
        -- ❌ Mark failed payments (Returned IB)
        ------------------------------------------------
        UPDATE sbcm
        SET sbcm.StatusId = 4,            
            sbcm.UpdatedDate = GETDATE()
        FROM [dbo].[SubBatchClientMapping] sbcm
        JOIN #PaymentRequested p ON sbcm.SubBatchClientMappingId = p.SubBatchClientMappingId
        WHERE EXISTS (
            SELECT 1
            FROM #TempExcelData b
            WHERE b.Type = 'IB'
              AND b.Particulars LIKE '%' + LTRIM(RTRIM(p.ClientName)) + '%'
        );

    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000), @ErrSeverity INT;
        SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
        RAISERROR(@ErrMsg, @ErrSeverity, 1);
    END CATCH
END
GO
