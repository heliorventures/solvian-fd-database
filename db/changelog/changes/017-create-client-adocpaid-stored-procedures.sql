--liquibase formatted sql

--changeset account:017-create-client-adocpaid-stored-procedures
--comment Create ClientAdocPaid stored procedures for insert and get operations
-- Insert ClientAdocPaid stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertClientAdocPaid
    @ClientId INT,
    @AdocPaid DECIMAL(18,2),
    @Comment NVARCHAR(1000) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
  ALTER   PROCEDURE [dbo].[InsertClientAdocPaid] 
    @ClientId INT,
    @AdocPaid DECIMAL(18,2),
    @Type NVARCHAR(10),
    @Comment NVARCHAR(1000) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate that the client exists and is active
        IF NOT EXISTS (SELECT 1 FROM dbo.Client WHERE ClientId = @ClientId AND IsActive = 1)
        BEGIN
            RAISERROR('Client with ID %d does not exist or is inactive', 16, 1, @ClientId);
            RETURN;
        END
        
        INSERT INTO dbo.ClientAdocPaid (
            ClientId, AdocPaid, Comment, CreatedBy
        )
        VALUES (
            @ClientId, @AdocPaid, @Comment, @CreatedBy
        );
        
        UPDATE dbo.Client
        SET AdocPaid =  ISNULL(AdocPaid, 0) + @AdocPaid,
            AmountPaid = AmountPaid + @AdocPaid,
            VPPPaid = CASE WHEN @Type = 'VPP' THEN VPPPaid + @AdocPaid ELSE VPPPaid END,
            NCLTPaid = CASE WHEN @Type = 'NCLT' THEN NCLTPaid + @AdocPaid ELSE NCLTPaid END,
            UpdatedBy =  CreatedBy,
            UpdatedDate = GETDATE()
        WHERE ClientId = @ClientId AND IsActive = 1

        SELECT SCOPE_IDENTITY() AS ClientAdocPaidId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get ClientAdocPaid by Client ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientAdocPaidByClientId
    @ClientId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        cap.ClientAdocPaidId,
        cap.ClientId,
        cap.AdocPaid,
        cap.Comment,
        cap.CreatedDate,
        cap.CreatedBy,
        c.ClientName,
        c.Email
    FROM dbo.ClientAdocPaid cap
    INNER JOIN dbo.Client c ON cap.ClientId = c.ClientId
    WHERE cap.ClientId = @ClientId
    ORDER BY cap.CreatedDate DESC;
END;

-- Get ClientAdocPaid by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientAdocPaidById
    @ClientAdocPaidId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        cap.ClientAdocPaidId,
        cap.ClientId,
        cap.AdocPaid,
        cap.Comment,
        cap.CreatedDate,
        cap.CreatedBy,
        c.ClientName,
        c.Email
    FROM dbo.ClientAdocPaid cap
    INNER JOIN dbo.Client c ON cap.ClientId = c.ClientId
    WHERE cap.ClientAdocPaidId = @ClientAdocPaidId;
END;

-- Get all ClientAdocPaid with pagination stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientAdocPaidByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'CreatedDate',
    @SortDirection NVARCHAR(4) = 'DESC',
    @ClientId INT = NULL,
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredClientAdocPaid AS (
        SELECT 
            cap.ClientAdocPaidId,
            cap.ClientId,
            cap.AdocPaid,
            cap.Comment,
            cap.CreatedDate,
            cap.CreatedBy,
            c.ClientName,
            c.Email,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN cap.CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN cap.CreatedDate END DESC,
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'ASC' THEN c.ClientName END ASC,
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'DESC' THEN c.ClientName END DESC,
                    CASE WHEN @SortColumn = 'AdocPaid' AND @SortDirection = 'ASC' THEN cap.AdocPaid END ASC,
                    CASE WHEN @SortColumn = 'AdocPaid' AND @SortDirection = 'DESC' THEN cap.AdocPaid END DESC
            ) AS RowNum
        FROM dbo.ClientAdocPaid cap
        INNER JOIN dbo.Client c ON cap.ClientId = c.ClientId
        WHERE (@ClientId IS NULL OR cap.ClientId = @ClientId)
        AND (@SearchTerm IS NULL OR 
             c.ClientName LIKE '%' + @SearchTerm + '%' OR 
             c.Email LIKE '%' + @SearchTerm + '%' OR
             cap.Comment LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        ClientAdocPaidId,
        ClientId,
        AdocPaid,
        Comment,
        CreatedDate,
        CreatedBy,
        ClientName,
        Email
    FROM FilteredClientAdocPaid
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.ClientAdocPaid cap
    INNER JOIN dbo.Client c ON cap.ClientId = c.ClientId
    WHERE (@ClientId IS NULL OR cap.ClientId = @ClientId)
    AND (@SearchTerm IS NULL OR 
         c.ClientName LIKE '%' + @SearchTerm + '%' OR 
         cap.Comment LIKE '%' + @SearchTerm + '%');
END;

-- Get ClientAdocPaid summary by Client stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientAdocPaidSummary
    @ClientId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        c.ClientId,
        c.ClientName,
        c.Email,
        COUNT(cap.ClientAdocPaidId) AS TotalAdocPaidRecords,
        ISNULL(SUM(cap.AdocPaid), 0) AS TotalAdocPaidAmount,
        ISNULL(AVG(cap.AdocPaid), 0) AS AverageAdocPaidAmount,
        ISNULL(MAX(cap.AdocPaid), 0) AS MaxAdocPaidAmount,
        ISNULL(MIN(cap.AdocPaid), 0) AS MinAdocPaidAmount,
        MAX(cap.CreatedDate) AS LastAdocPaidDate
    FROM dbo.Client c
    LEFT JOIN dbo.ClientAdocPaid cap ON c.ClientId = cap.ClientId
    WHERE (@ClientId IS NULL OR c.ClientId = @ClientId)
    AND c.IsActive = 1
    GROUP BY c.ClientId, c.ClientName, c.Email
    ORDER BY c.ClientName;
END;
