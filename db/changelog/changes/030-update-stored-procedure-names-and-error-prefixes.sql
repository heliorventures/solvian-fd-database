--liquibase formatted sql

--changeset kabinator:030-update-stored-procedure-names-and-error-prefixes
--comment Update stored procedure names and add error message prefixes for API identification

-- Drop old stored procedures and create new ones with updated names
IF OBJECT_ID('[dbo].[GetSubBatchClientMappingByFileOperationId]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[GetSubBatchClientMappingByFileOperationId]
GO

IF OBJECT_ID('[dbo].[UpdateSubBatchClientMapping]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[UpdateSubBatchClientMapping]
GO

IF OBJECT_ID('[dbo].[OperationClientPaymentFinalize]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[OperationClientPaymentFinalize]
GO

-- Create GetSubBatchClientMappingByFileOperationId stored procedure (renamed from GetClientPaymentStatusForReview)
CREATE PROCEDURE [dbo].[GetSubBatchClientMappingByFileOperationId]
    @FileOperationId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validate input parameter
        IF @FileOperationId IS NULL OR @FileOperationId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid FileOperationId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END

        -- Check if FileOperationId exists
        IF NOT EXISTS (SELECT 1 FROM [dbo].[FileOperation] WHERE FileOperationId = @FileOperationId)
        BEGIN
            RAISERROR('Record not found: FileOperationId %d does not exist.', 16, 1, @FileOperationId);
            RETURN;
        END

        -- Get client payment status data for review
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
        FROM [dbo].[FileOperation] fo
        INNER JOIN [dbo].[SubBatchClientMapping] sbcm ON fo.SubBatchDetailId = sbcm.SubBatchDetailId
        INNER JOIN [dbo].[Client] c ON sbcm.ClientId = c.ClientId
        LEFT JOIN [dbo].[ClientPaymentStatus] cps ON sbcm.StatusId = cps.ClientPaymentStatusId
        WHERE fo.FileOperationId = @FileOperationId
        ORDER BY c.ClientName;

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Create UpdateSubBatchClientMapping stored procedure (renamed from UpdateClientPaymentStatus)
CREATE PROCEDURE [dbo].[UpdateSubBatchClientMapping]
    @SubBatchClientMappingId INT,
    @StatusId INT,
    @UpdatedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate input parameters
        IF @SubBatchClientMappingId IS NULL OR @SubBatchClientMappingId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid SubBatchClientMappingId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END
        
        IF @StatusId IS NULL OR @StatusId <= 0
        BEGIN
            RAISERROR('Validation failed: Invalid StatusId provided. Must be a positive integer.', 16, 1);
            RETURN;
        END
        
        -- Check if SubBatchClientMappingId exists
        IF NOT EXISTS (SELECT 1 FROM dbo.SubBatchClientMapping WHERE SubBatchClientMappingId = @SubBatchClientMappingId)
        BEGIN
            RAISERROR('Record not found: SubBatchClientMappingId %d does not exist.', 16, 1, @SubBatchClientMappingId);
            RETURN;
        END
        
        -- Check if StatusId exists
        IF NOT EXISTS (SELECT 1 FROM dbo.ClientPaymentStatus WHERE ClientPaymentStatusId = @StatusId AND IsActive = 1)
        BEGIN
            RAISERROR('Record not found: StatusId %d does not exist or is not active.', 16, 1, @StatusId);
            RETURN;
        END
        
        -- Update the status
        UPDATE dbo.SubBatchClientMapping
        SET 
            StatusId = @StatusId,
            UpdatedDate = GETDATE()
        WHERE SubBatchClientMappingId = @SubBatchClientMappingId;
        
        -- If updating to 'Completed' status, set PaymentDate
        IF EXISTS (SELECT 1 FROM dbo.ClientPaymentStatus WHERE ClientPaymentStatusId = @StatusId AND StatusName = 'Completed')
        BEGIN
            UPDATE dbo.SubBatchClientMapping
            SET PaymentDate = GETDATE()
            WHERE SubBatchClientMappingId = @SubBatchClientMappingId AND PaymentDate IS NULL;
        END
        
        PRINT 'Client payment status updated successfully.';
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Create OperationClientPaymentFinalize stored procedure (renamed from UpdateClientPaymentAfterReview)
CREATE PROCEDURE [dbo].[OperationClientPaymentFinalize]
    @FileOperationId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SubBatchDetailId INT;
    DECLARE @CompletedBatchStatusId INT;
    DECLARE @CompletedFileOperationStatusId INT;
    DECLARE @CompletedClientPaymentStatusId INT;

    -- Get the SubBatchDetailId from FileOperationId
    SELECT @SubBatchDetailId = SubBatchDetailId
    FROM dbo.FileOperation
    WHERE FileOperationId = @FileOperationId;

    -- Get Completed status ids
    SELECT @CompletedBatchStatusId = BatchStatusId
    FROM dbo.BatchStatus
    WHERE StatusName = 'Completed';

    SELECT @CompletedFileOperationStatusId = FileOperationStatusId
    FROM dbo.FileOperationStatus
    WHERE [Name] = 'Completed';
    
    SELECT @CompletedClientPaymentStatusId = ClientPaymentStatusId
    FROM dbo.ClientPaymentStatus
    WHERE StatusName = 'Completed';

    BEGIN TRANSACTION;

    -- Update Client payments
    UPDATE c
    SET 
        c.AmountPaid = c.AmountPaid + 
                       CASE WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount ELSE sbcm.NCLTAmount END,
        c.Tenure = c.Tenure - 1,
        c.VPPPaid = c.VPPPaid + 
                    CASE WHEN fo.Type = 'VPP' THEN sbcm.VPPAmount ELSE 0 END,
        c.NCLTPaid = c.NCLTPaid + 
                     CASE WHEN fo.Type = 'VPP' THEN 0 ELSE sbcm.NCLTAmount END
    FROM dbo.FileOperation fo
    INNER JOIN dbo.SubBatchClientMapping sbcm 
        ON fo.SubBatchDetailId = sbcm.SubBatchDetailId 
       AND sbcm.StatusId = @CompletedClientPaymentStatusId 
    INNER JOIN dbo.Client c 
        ON sbcm.ClientId = c.ClientId
    WHERE fo.FileOperationId = @FileOperationId;

    -- Update FileOperation to Completed
    UPDATE dbo.FileOperation
    SET FileOperationStatusId = @CompletedFileOperationStatusId
    WHERE FileOperationId = @FileOperationId;

    -- If all FileOperations under SubBatchDetail are completed → update SubBatch
    IF NOT EXISTS (
        SELECT 1
        FROM dbo.FileOperation
        WHERE SubBatchDetailId = @SubBatchDetailId
          AND FileOperationStatusId <> @CompletedFileOperationStatusId
    )
    BEGIN
        UPDATE dbo.SubBatchDetails
        SET BatchStatusId = @CompletedBatchStatusId
        WHERE SubBatchDetailId = @SubBatchDetailId;
    END

    COMMIT TRANSACTION;
END;
GO

-- Update existing stored procedures with error message prefixes
-- Update OperationBatchCreation stored procedure with error prefixes
IF OBJECT_ID('[dbo].[OperationBatchCreation]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[OperationBatchCreation]
GO

CREATE PROCEDURE [dbo].[OperationBatchCreation]
    @Year INT,
    @Month INT,
    @BatchId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @NewBatchDetailId INT;
        DECLARE @BatchName NVARCHAR(200);
        DECLARE @BatchSize INT = 10;
        DECLARE @IsNCLT bit;
        
        SELECT @IsNCLT = CAST([Value] AS BIT)
        FROM Configuration 
        WHERE [Key] = 'IsNCLT';

        SELECT @BatchSize = CAST([Value] AS INT)
        FROM Configuration 
        WHERE [Key] = 'BATCHSIZE';

        -- Check for duplicate BatchDetails
        IF EXISTS (
            SELECT 1 
            FROM dbo.BatchDetails 
            WHERE Year = @Year 
              AND Month = @Month 
              AND BatchId = @BatchId
        )
                 BEGIN
             RAISERROR('Duplicate entry: BatchDetails already exists for the given Year, Month, and BatchId.', 16, 1);
             RETURN;
         END

         -- Check if batch is already in process
         IF EXISTS (SELECT * FROM dbo.BatchDetails WHERE IsActive = 1)
         BEGIN
             RAISERROR('Business rule violation: Batch is already in process. Please complete the batch before generating a new batch.', 16, 1);
             RETURN;
         END

         -- Get BatchName
        SELECT @BatchName = BatchName 
        FROM dbo.Batch 
        WHERE BatchId = @BatchId;

        -- Insert into BatchDetails
        INSERT INTO dbo.BatchDetails (Year, Month, BatchId, Name, CreatedDate)
        VALUES (@Year, @Month, @BatchId, @BatchName, GETDATE());

        SET @NewBatchDetailId = SCOPE_IDENTITY();

        -- Temp table for clients
        CREATE TABLE #TempClients
        (
            RowNum INT IDENTITY(1,1),
            ClientId INT,
            BankName NVARCHAR(250),
            FDAmount DECIMAL(18,2),
            MonthlyPayable_vpp DECIMAL(18,2),
            MonthlyPayable_nclt DECIMAL(18,2)
        );

        INSERT INTO #TempClients (ClientId, BankName, FDAmount, MonthlyPayable_vpp, MonthlyPayable_nclt)
        SELECT
            ClientId,
            BankName,
            FDAmount,
            ISNULL(CAST(
                ROUND(
                    CASE
                        WHEN OwnershipPer = 0 THEN NULL
                        WHEN OwnershipPer = 40 THEN
                            (0.4 * FDAmount - VPPPaid) / Tenure
                        WHEN OwnershipPer = 100 AND @IsNCLT = 0 THEN
                            (FDAmount - AmountPaid) / Tenure
                        WHEN OwnershipPer = 100 AND @IsNCLT = 1 THEN
                            CASE
                                WHEN (0.4 * FDAmount - VPPPaid) > 0 THEN
                                    (0.4 * FDAmount - VPPPaid) / Tenure
                                ELSE NULL
                            END
                        ELSE NULL
                    END, 2
                ) AS DECIMAL(18,2)
            ), 0) AS MonthlyPayable_vpp,

            ISNULL(CAST(
                ROUND(
                    CASE
                        WHEN OwnershipPer = 100 AND NCLTPaid = 1 AND (0.4 * FDAmount - VPPPaid) > 0 THEN
                            (0.6 * FDAmount - NCLTPaid) / Tenure
                        WHEN OwnershipPer = 100 AND NCLTPaid = 1 AND (0.4 * FDAmount - VPPPaid) <= 0 THEN
                            (FDAmount - AmountPaid) / Tenure
                        ELSE NULL
                    END, 2
                ) AS DECIMAL(18,2)
            ), 0) AS MonthlyPayable_nclt
        FROM dbo.Client
        WHERE BatchId = @BatchId
        ORDER BY BankName, ClientId;

        DECLARE @SubBatchNum INT;
        DECLARE @RowCount INT, @Counter INT, @CurrentSubBatchDetailId INT;

        ------------------------
        -- BANK OF MAHARASHTRA
        ------------------------
        SET @SubBatchNum = 1;
        SET @Counter = 1;
        SELECT @RowCount = COUNT(*) 
        FROM #TempClients WHERE BankName = 'BANK OF MAHARASHTRA';
        DECLARE @subBatchName NVARCHAR(250);
        DECLARE @FileOperationStatusId INT;
        SELECT @FileOperationStatusId = FileOperationStatusId from FileOperationStatus where [Name] ='Ready To Download'
        WHILE @Counter <= @RowCount
        BEGIN
            SET @subBatchName = CAST(@Year AS NVARCHAR(10)) + '_' + CAST(@Month AS NVARCHAR(10)) +'_' + @BatchName + '-' + CAST(@SubBatchNum AS NVARCHAR(10));
            INSERT INTO dbo.SubBatchDetails (BatchDetailId, SubBatchName, BatchStatusId,BankType)
            VALUES (@NewBatchDetailId,@subBatchName , 1,'BANK OF MAHARASHTRA');

            SET @CurrentSubBatchDetailId = SCOPE_IDENTITY();

            INSERT INTO dbo.SubBatchClientMapping (SubBatchDetailId, ClientId, VPPAmount, NCLTAmount, IsActive)
            SELECT @CurrentSubBatchDetailId, ClientId, MonthlyPayable_vpp, MonthlyPayable_nclt, 1
            FROM (
                SELECT ClientId, MonthlyPayable_vpp, MonthlyPayable_nclt
                FROM #TempClients
                WHERE BankName = 'BANK OF MAHARASHTRA'
                ORDER BY ClientId
                OFFSET (@Counter - 1) ROWS FETCH NEXT @BatchSize ROWS ONLY
            ) AS BatchSet;

            UPDATE s SET 
                NoOfFD = agg.FDCount,
                VPPAmount = agg.TotalVPP,
                NCLTAmount = agg.TotalNCLT
            FROM dbo.SubBatchDetails s
            INNER JOIN (
                SELECT 
                    SubBatchDetailId,
                    COUNT(*) AS FDCount,
                    SUM(VPPAmount) AS TotalVPP,
                    SUM(NCLTAmount) AS TotalNCLT
                FROM dbo.SubBatchClientMapping
                WHERE SubBatchDetailId = @CurrentSubBatchDetailId
                GROUP BY SubBatchDetailId
            ) AS agg ON s.SubBatchDetailId = agg.SubBatchDetailId;

            IF @IsNCLT = 0 
            BEGIN
                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('VPP',@subBatchName + '_VPP',@FileOperationStatusId,@CurrentSubBatchDetailId)
            END
            ELSE 
            BEGIN 
                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('VPP',@subBatchName + '_VPP',@FileOperationStatusId,@CurrentSubBatchDetailId)

                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('NCLT',@subBatchName + '_NCLT',@FileOperationStatusId,@CurrentSubBatchDetailId)
            END
            SET @Counter += @BatchSize;
            SET @SubBatchNum += 1;
        END

        ------------------------
        -- OTHER BANKS
        ------------------------
        SET @Counter = 1;
        SELECT @RowCount = COUNT(*) 
        FROM #TempClients WHERE BankName <> 'BANK OF MAHARASHTRA';

        WHILE @Counter <= @RowCount
        BEGIN
            SET @subBatchName = CAST(@Year AS NVARCHAR(10)) + '_' + CAST(@Month AS NVARCHAR(10)) +'_' + @BatchName + '-' + CAST(@SubBatchNum AS NVARCHAR(10));
            INSERT INTO dbo.SubBatchDetails (BatchDetailId, SubBatchName, BatchStatusId,BankType)
            VALUES (@NewBatchDetailId, @subBatchName, 1,'OTHER');

            SET @CurrentSubBatchDetailId = SCOPE_IDENTITY();

            INSERT INTO dbo.SubBatchClientMapping (SubBatchDetailId, ClientId, VPPAmount, NCLTAmount, IsActive)
            SELECT @CurrentSubBatchDetailId, ClientId, MonthlyPayable_vpp, MonthlyPayable_nclt, 1
            FROM (
                SELECT ClientId, MonthlyPayable_vpp, MonthlyPayable_nclt
                FROM #TempClients
                WHERE BankName <> 'BANK OF MAHARASHTRA'
                ORDER BY ClientId
                OFFSET (@Counter - 1) ROWS FETCH NEXT @BatchSize ROWS ONLY
            ) AS BatchSet;

            UPDATE s SET 
                NoOfFD = agg.FDCount,
                VPPAmount = agg.TotalVPP,
                NCLTAmount = agg.TotalNCLT
            FROM dbo.SubBatchDetails s
            INNER JOIN (
                SELECT 
                    SubBatchDetailId,
                    COUNT(*) AS FDCount,
                    SUM(VPPAmount) AS TotalVPP,
                    SUM(NCLTAmount) AS TotalNCLT
                FROM dbo.SubBatchClientMapping
                WHERE SubBatchDetailId = @CurrentSubBatchDetailId
                GROUP BY SubBatchDetailId
            ) AS agg ON s.SubBatchDetailId = agg.SubBatchDetailId;

            IF @IsNCLT = 0 
            BEGIN
                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('VPP',@subBatchName + '_VPP',@FileOperationStatusId,@CurrentSubBatchDetailId)
            END
            ELSE 
            BEGIN 
                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('VPP',@subBatchName + '_VPP',@FileOperationStatusId,@CurrentSubBatchDetailId)

                INSERT INTO FileOperation(Type,DownloadFileName,FileOperationStatusId,SubBatchDetailId)
                VALUES ('NCLT',@subBatchName + '_NCLT',@FileOperationStatusId,@CurrentSubBatchDetailId)
            END

            SET @Counter += @BatchSize;
            SET @SubBatchNum += 1;
        END

        DROP TABLE #TempClients;

        PRINT 'Batch creation completed successfully.';
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO