--liquibase formatted sql

--changeset account:019-create-auditlog-stored-procedures
--comment Create AuditLog stored procedures for logging and retrieving audit information

-- Insert Audit Log stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertAuditLog
    @TableName NVARCHAR(100),
    @RecordId NVARCHAR(50),
    @Operation NVARCHAR(20),
    @ColumnChanges NVARCHAR(MAX),
    @UserId NVARCHAR(50) = NULL,
    @UserName NVARCHAR(100) = NULL,
    @IPAddress NVARCHAR(45) = NULL,
    @UserAgent NVARCHAR(500) = NULL,
    @SessionId NVARCHAR(100) = NULL,
    @AdditionalInfo NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.AuditLog (
            TableName, RecordId, Operation, ColumnChanges, UserId, UserName,
            IPAddress, UserAgent, SessionId, AdditionalInfo
        )
        VALUES (
            @TableName, @RecordId, @Operation, @ColumnChanges, @UserId, @UserName,
            @IPAddress, @UserAgent, @SessionId, @AdditionalInfo
        );
        
        SELECT SCOPE_IDENTITY() AS AuditLogId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get Audit Log by Table and Record ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAuditLogByTableAndRecord
    @TableName NVARCHAR(100),
    @RecordId NVARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    SELECT 
        AuditLogId,
        TableName,
        RecordId,
        Operation,
        ColumnChanges,
        UserId,
        UserName,
        IPAddress,
        UserAgent,
        SessionId,
        CreatedDate,
        AdditionalInfo
    FROM dbo.AuditLog
    WHERE TableName = @TableName AND RecordId = @RecordId
    ORDER BY CreatedDate DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.AuditLog
    WHERE TableName = @TableName AND RecordId = @RecordId;
END;

-- Get Audit Log by Table stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAuditLogByTable
    @TableName NVARCHAR(100),
    @PageNumber INT = 1,
    @PageSize INT = 50,
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @Operation NVARCHAR(20) = NULL,
    @UserId NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    SELECT 
        AuditLogId,
        TableName,
        RecordId,
        Operation,
        ColumnChanges,
        UserId,
        UserName,
        IPAddress,
        UserAgent,
        SessionId,
        CreatedDate,
        AdditionalInfo
    FROM dbo.AuditLog
    WHERE TableName = @TableName
    AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
    AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    AND (@Operation IS NULL OR Operation = @Operation)
    AND (@UserId IS NULL OR UserId = @UserId)
    ORDER BY CreatedDate DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.AuditLog
    WHERE TableName = @TableName
    AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
    AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    AND (@Operation IS NULL OR Operation = @Operation)
    AND (@UserId IS NULL OR UserId = @UserId);
END;

-- Get Audit Log by User stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAuditLogByUser
    @UserId NVARCHAR(50),
    @PageNumber INT = 1,
    @PageSize INT = 50,
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @TableName NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    SELECT 
        AuditLogId,
        TableName,
        RecordId,
        Operation,
        ColumnChanges,
        UserId,
        UserName,
        IPAddress,
        UserAgent,
        SessionId,
        CreatedDate,
        AdditionalInfo
    FROM dbo.AuditLog
    WHERE UserId = @UserId
    AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
    AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    AND (@TableName IS NULL OR TableName = @TableName)
    ORDER BY CreatedDate DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.AuditLog
    WHERE UserId = @UserId
    AND (@StartDate IS NULL OR CreatedDate >= @StartDate)
    AND (@EndDate IS NULL OR CreatedDate <= @EndDate)
    AND (@TableName IS NULL OR TableName = @TableName);
END;

-- Get Audit Log Summary stored procedure
CREATE OR ALTER PROCEDURE dbo.GetAuditLogSummary
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @TableName NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Set default date range to last 30 days if not provided
    IF @StartDate IS NULL
        SET @StartDate = DATEADD(day, -30, GETUTCDATE());
    IF @EndDate IS NULL
        SET @EndDate = GETUTCDATE();
    
    -- Summary by Table
    SELECT 
        TableName,
        COUNT(*) AS TotalChanges,
        SUM(CASE WHEN Operation = 'INSERT' THEN 1 ELSE 0 END) AS InsertCount,
        SUM(CASE WHEN Operation = 'UPDATE' THEN 1 ELSE 0 END) AS UpdateCount,
        SUM(CASE WHEN Operation = 'DELETE' THEN 1 ELSE 0 END) AS DeleteCount,
        COUNT(DISTINCT UserId) AS UniqueUsers,
        MIN(CreatedDate) AS FirstChange,
        MAX(CreatedDate) AS LastChange
    FROM dbo.AuditLog
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
    AND (@TableName IS NULL OR TableName = @TableName)
    GROUP BY TableName
    ORDER BY TotalChanges DESC;
    
    -- Summary by User
    SELECT 
        UserId,
        UserName,
        COUNT(*) AS TotalChanges,
        COUNT(DISTINCT TableName) AS TablesModified,
        SUM(CASE WHEN Operation = 'INSERT' THEN 1 ELSE 0 END) AS InsertCount,
        SUM(CASE WHEN Operation = 'UPDATE' THEN 1 ELSE 0 END) AS UpdateCount,
        SUM(CASE WHEN Operation = 'DELETE' THEN 1 ELSE 0 END) AS DeleteCount,
        MIN(CreatedDate) AS FirstActivity,
        MAX(CreatedDate) AS LastActivity
    FROM dbo.AuditLog
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
    AND (@TableName IS NULL OR TableName = @TableName)
    AND UserId IS NOT NULL
    GROUP BY UserId, UserName
    ORDER BY TotalChanges DESC;
    
    -- Summary by Operation
    SELECT 
        Operation,
        COUNT(*) AS TotalCount,
        COUNT(DISTINCT TableName) AS TablesAffected,
        COUNT(DISTINCT UserId) AS UniqueUsers
    FROM dbo.AuditLog
    WHERE CreatedDate BETWEEN @StartDate AND @EndDate
    AND (@TableName IS NULL OR TableName = @TableName)
    GROUP BY Operation
    ORDER BY TotalCount DESC;
END;

-- Get Recent Audit Log stored procedure
CREATE OR ALTER PROCEDURE dbo.GetRecentAuditLog
    @Hours INT = 24,
    @PageNumber INT = 1,
    @PageSize INT = 100
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    DECLARE @StartDate DATETIME2 = DATEADD(hour, -@Hours, GETUTCDATE());
    
    SELECT 
        AuditLogId,
        TableName,
        RecordId,
        Operation,
        ColumnChanges,
        UserId,
        UserName,
        IPAddress,
        UserAgent,
        SessionId,
        CreatedDate,
        AdditionalInfo
    FROM dbo.AuditLog
    WHERE CreatedDate >= @StartDate
    ORDER BY CreatedDate DESC
    OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.AuditLog
    WHERE CreatedDate >= @StartDate;
END;
