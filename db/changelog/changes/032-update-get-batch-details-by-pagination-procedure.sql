--liquibase formatted sql

--changeset kabinator:032-update-get-batch-details-by-pagination-procedure
--comment Update GetBatchDetailsByPagination stored procedure to add BatchId parameter and improve filtering

-- Update stored procedure to add BatchId parameter and improve filtering
IF OBJECT_ID('[dbo].[GetBatchDetailsByPagination]', 'P') IS NOT NULL
    DROP PROCEDURE [dbo].[GetBatchDetailsByPagination]
GO

CREATE PROCEDURE [dbo].[GetBatchDetailsByPagination]
	@PageNumber INT = 1,
	@PageSize INT = 10,
	@Year INT = NULL,
	@Month INT = NULL,
	@BatchId INT = NULL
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
			bd.CreatedDate,
			IIF(bd.IsActive = 1, 'InProgress', 'Completed') as status
		FROM dbo.BatchDetails bd
		LEFT JOIN dbo.SubBatchDetails sbd
			ON bd.BatchDetailId = sbd.BatchDetailId
		WHERE (@Year IS NULL OR bd.Year = @Year)
			AND (@Month IS NULL OR bd.Month = @Month)
			AND (@BatchId IS NULL OR bd.BatchId = @BatchId)
		GROUP BY 
			bd.BatchDetailId, bd.Year, bd.Month, bd.BatchId, bd.Name, bd.CreatedDate, bd.IsActive
	)
	SELECT *
	FROM BatchWithTotals
	ORDER BY CreatedDate DESC
	OFFSET (@PageNumber - 1) * @PageSize ROWS
	FETCH NEXT @PageSize ROWS ONLY;
END
GO
