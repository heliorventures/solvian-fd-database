--liquibase formatted sql

--changeset kabinator:029-create-operation-batch-creation-procedure
--comment Create OperationBatchCreation stored procedure for batch creation with sub-batch processing

ALTER TABLE [dbo].[BatchDetails]
ADD IsActive BIT NOT NULL CONSTRAINT DF_BatchDetails_IsActive DEFAULT (1);

-- Create stored procedure for operation batch creation
IF OBJECT_ID('[dbo].[OperationBatchCreation]', 'P') IS NOT NULL
    DROP PROCEDURE dbo.[OperationBatchCreation]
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
        INSERT INTO dbo.BatchDetails (Year, Month, BatchId, Name, CreatedDate,IsActive)
        VALUES (@Year, @Month, @BatchId, @BatchName, GETDATE(),1);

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
                        WHEN OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * FDAmount - VPPPaid) > 0 THEN
                            (0.6 * FDAmount - NCLTPaid) / Tenure
                        WHEN OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * FDAmount - VPPPaid) <= 0 THEN
                            (FDAmount - AmountPaid) / Tenure
                        ELSE NULL
                    END, 2
                ) AS DECIMAL(18,2)
            ), 0) AS MonthlyPayable_nclt
        FROM dbo.Client
        WHERE BatchId = @BatchId AND OwnershipPer != 0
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
        --SET @SubBatchNum = 1;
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
END
Go
IF OBJECT_ID('[dbo].[OperationClientPaymentFinalize]', 'P') IS NOT NULL
    DROP PROCEDURE dbo.[OperationClientPaymentFinalize]
GO
CREATE PROCEDURE [dbo].[OperationClientPaymentFinalize]
    @FileOperationId INT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @BatchDetailId INT;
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

	SELECT @BatchDetailId = BatchDetailId 
	FROM dbo.SubBatchDetails
	WHERE SubBatchDetailId = @SubBatchDetailId;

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
	
	IF NOT EXISTS (SELECT 1 from dbo.SubBatchDetails Where BatchDetailId = @BatchDetailId and BatchStatusId <> @CompletedBatchStatusId)
	BEGIN
		UPDATE dbo.BatchDetails SET isActive = 0 WHERE BatchDetailId = @BatchDetailId
	END 

    COMMIT TRANSACTION;
END;
Go
IF OBJECT_ID('[dbo].[GetClientByPagination]', 'P') IS NOT NULL
    DROP PROCEDURE dbo.[GetClientByPagination]
GO
CREATE PROCEDURE [dbo].[GetClientByPagination]
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientId',
    @SortDirection NVARCHAR(4) = 'ASC',
    @ClientName VARCHAR(255) = NULL,
    @BatchId INT = NULL,
    @FDNumber NVARCHAR(50) = NULL,
    @City NVARCHAR(100) = NULL,
    @CompanyName NVARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @IsNCLT BIT;

    -- Get IsNCLT value from Configuration table
    SELECT @IsNCLT = CAST([Value] AS BIT)
    FROM Configuration 
    WHERE [Key] = 'IsNCLT';

    SET @SQL = N'
        WITH ClientPaged AS (
            SELECT 
                c.*,
                COUNT(*) OVER() AS TotalRecords,

                -- MonthlyPayable_vpp
                ISNULL(CAST(
                    ROUND(
                        CASE
                            WHEN c.OwnershipPer = 0 THEN NULL
                            WHEN c.OwnershipPer = 40 THEN
                                (0.4 * c.FDAmount - c.VPPPaid) / c.Tenure
                            WHEN c.OwnershipPer = 100 AND @IsNCLT = 0 THEN
                                (c.FDAmount - c.AmountPaid) / c.Tenure
                            WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 THEN
                                CASE
                                    WHEN (0.4 * c.FDAmount - c.VPPPaid) > 0 THEN
                                        (0.4 * c.FDAmount - c.VPPPaid) / c.Tenure
                                    ELSE NULL
                                END
                            ELSE NULL
                        END, 2
                    ) AS DECIMAL(18,2)
                ), 0) AS MonthlyPayable_vpp,

                -- MonthlyPayable_nclt
                ISNULL(CAST(
                    ROUND(
                        CASE
                            WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * c.FDAmount - c.VPPPaid) > 0 THEN
                                (0.6 * c.FDAmount - c.NCLTPaid) / c.Tenure
                            WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * c.FDAmount - c.VPPPaid) <= 0 THEN
                                (c.FDAmount - c.AmountPaid) / c.Tenure
                            ELSE NULL
                        END, 2
                    ) AS DECIMAL(18,2)
                ), 0) AS MonthlyPayable_nclt

            FROM dbo.Client c
            WHERE c.IsActive = 1
              AND (@ClientName IS NULL OR c.ClientName LIKE ''%'' + @ClientName + ''%'')
              AND (@BatchId IS NULL OR c.BatchId = @BatchId)
              AND (@FDNumber IS NULL OR c.FDNumber = @FDNumber)
              AND (@City IS NULL OR c.City LIKE ''%'' + @City + ''%'')
              AND (@CompanyName IS NULL OR c.CompanyName LIKE ''%'' + @CompanyName + ''%'')
        )
        SELECT *
        FROM ClientPaged
        ORDER BY ' + QUOTENAME(@SortColumn) + ' ' + @SortDirection + '
        OFFSET @Offset ROWS
        FETCH NEXT @PageSize ROWS ONLY';

    EXEC sp_executesql 
        @SQL,
        N'@ClientName VARCHAR(255), @BatchId INT, @FDNumber NVARCHAR(50), 
          @City NVARCHAR(100), @CompanyName NVARCHAR(255), @Offset INT, 
          @PageSize INT, @IsNCLT BIT',
        @ClientName, @BatchId, @FDNumber, @City, @CompanyName, @Offset, @PageSize, @IsNCLT;
END;
GO

