--liquibase formatted sql

--changeset kabinator:017-create-subbatchclientmapping-table-and-procedures
--comment Create SubBatchClientMapping table and related stored procedures

-- Create SubBatchClientMapping table
CREATE TABLE dbo.SubBatchClientMapping
(
    SubBatchClientMappingId INT IDENTITY(1,1) PRIMARY KEY,    
    SubBatchDetailId INT NOT NULL,
    ClientId INT NOT NULL,
    VPPAmount DECIMAL(18,2) NOT NULL,
    NCLTAmount DECIMAL(18,2) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    PaymentDate DATETIME NULL,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedDate DATETIME NULL,

    CONSTRAINT FK_SubBatchClientMapping_Client FOREIGN KEY (ClientId)
        REFERENCES dbo.Client(ClientId),

    CONSTRAINT FK_SubBatchClientMapping_SubBatchDetail FOREIGN KEY (SubBatchDetailId)
        REFERENCES dbo.SubBatchDetails(SubBatchDetailId)
);

-- Create OperationBatchCreation stored procedure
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

-- Create GetBatchDetailsByPagination stored procedure
CREATE PROCEDURE [dbo].[GetBatchDetailsByPagination]
	@PageNumber INT = 1,
	@PageSize INT = 10,
	@Year INT = NULL,
	@Month INT = NULL,
	@BatchId INt  = null
AS
BEGIN
    SET NOCOUNT ON;

	WITH BatchWithTotals AS
	(
		SELECT 
			bd.BatchDetailId,
			bd.Year,
			bd.Month,
			bd.Name,
			SUM(ISNULL(sbd.NoOfFD,0)) AS TotalFD,
			SUM(ISNULL(sbd.VPPAmount,0)) AS TotalVPP,
			SUM(ISNULL(sbd.NCLTAmount,0)) AS TotalNCLT,
			bd.CreatedDate
		FROM dbo.BatchDetails bd
		LEFT JOIN dbo.SubBatchDetails sbd
			ON bd.BatchDetailId = sbd.BatchDetailId
		WHERE (@Year IS NULL OR bd.Year = @Year)
			AND (@Month IS NULL OR bd.Month = @Month)
			AND (@BatchId IS NULL OR bd.BatchId = @BatchId)
		GROUP BY 
			bd.BatchDetailId, bd.Year, bd.Month, bd.BatchId, bd.Name, bd.CreatedDate
	)
	SELECT *
	FROM BatchWithTotals
	ORDER BY CreatedDate DESC
	OFFSET (@PageNumber - 1) * @PageSize ROWS
	FETCH NEXT @PageSize ROWS ONLY;
END

-- Create GetSubBatchDetails stored procedure
CREATE PROCEDURE [dbo].[GetSubBatchDetails]
    @BatchDetailId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT * FROM dbo.SubBatchDetails WHERE BatchDetailId = @BatchDetailId;
END;
