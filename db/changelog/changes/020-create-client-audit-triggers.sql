--liquibase formatted sql

--changeset account:020-create-client-audit-triggers
--comment Create triggers for Client table to automatically log changes to AuditLog

-- Create trigger for Client table INSERT operations
CREATE OR ALTER TRIGGER tr_Client_Insert_Audit
ON dbo.Client
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TableName NVARCHAR(100) = 'Client';
    DECLARE @Operation NVARCHAR(20) = 'INSERT';
    DECLARE @ColumnChanges NVARCHAR(MAX);
    DECLARE @RecordId NVARCHAR(50);
    DECLARE @UserId NVARCHAR(50) = SYSTEM_USER;
    DECLARE @UserName NVARCHAR(100) = SYSTEM_USER;
    
    -- Process each inserted record
    DECLARE insert_cursor CURSOR FOR
    SELECT ClientId FROM inserted;
    
    OPEN insert_cursor;
    FETCH NEXT FROM insert_cursor INTO @RecordId;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Build JSON for inserted values
        SELECT @ColumnChanges = (
            SELECT 
                'ClientCode' AS ColumnName,
                NULL AS OldValue,
                ClientCode AS NewValue
            FROM inserted WHERE ClientId = @RecordId
            FOR JSON PATH
        );
        
        -- Insert audit log
        INSERT INTO dbo.AuditLog (
            TableName, RecordId, Operation, ColumnChanges, UserId, UserName
        )
        VALUES (
            @TableName, @RecordId, @Operation, @ColumnChanges, @UserId, @UserName
        );
        
        FETCH NEXT FROM insert_cursor INTO @RecordId;
    END
    
    CLOSE insert_cursor;
    DEALLOCATE insert_cursor;
END;

-- Create trigger for Client table UPDATE operations
CREATE OR ALTER TRIGGER tr_Client_Update_Audit
ON dbo.Client
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TableName NVARCHAR(100) = 'Client';
    DECLARE @Operation NVARCHAR(20) = 'UPDATE';
    DECLARE @ColumnChanges NVARCHAR(MAX);
    DECLARE @RecordId NVARCHAR(50);
    DECLARE @UserId NVARCHAR(50) = SYSTEM_USER;
    DECLARE @UserName NVARCHAR(100) = SYSTEM_USER;
    
    -- Process each updated record
    DECLARE update_cursor CURSOR FOR
    SELECT i.ClientId FROM inserted i INNER JOIN deleted d ON i.ClientId = d.ClientId;
    
    OPEN update_cursor;
    FETCH NEXT FROM update_cursor INTO @RecordId;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Build JSON for changed columns only
        SELECT @ColumnChanges = (
            SELECT 
                'ClientCode' AS ColumnName,
                d.ClientCode AS OldValue,
                i.ClientCode AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.ClientCode != d.ClientCode OR (i.ClientCode IS NULL AND d.ClientCode IS NOT NULL) OR (i.ClientCode IS NOT NULL AND d.ClientCode IS NULL))
            
            UNION ALL
            
            SELECT 
                'ClientName' AS ColumnName,
                d.ClientName AS OldValue,
                i.ClientName AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.ClientName != d.ClientName OR (i.ClientName IS NULL AND d.ClientName IS NOT NULL) OR (i.ClientName IS NOT NULL AND d.ClientName IS NULL))
            
            UNION ALL
            
            SELECT 
                'Email' AS ColumnName,
                d.Email AS OldValue,
                i.Email AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.Email != d.Email OR (i.Email IS NULL AND d.Email IS NOT NULL) OR (i.Email IS NOT NULL AND d.Email IS NULL))
            
            UNION ALL
            
            SELECT 
                'Phone' AS ColumnName,
                d.Phone AS OldValue,
                i.Phone AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.Phone != d.Phone OR (i.Phone IS NULL AND d.Phone IS NOT NULL) OR (i.Phone IS NOT NULL AND d.Phone IS NULL))
            
            UNION ALL
            
            SELECT 
                'NetPayable' AS ColumnName,
                CAST(d.NetPayable AS NVARCHAR(50)) AS OldValue,
                CAST(i.NetPayable AS NVARCHAR(50)) AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.NetPayable != d.NetPayable OR (i.NetPayable IS NULL AND d.NetPayable IS NOT NULL) OR (i.NetPayable IS NOT NULL AND d.NetPayable IS NULL))
            
            UNION ALL
            
            SELECT 
                'AdocPaid' AS ColumnName,
                CAST(d.AdocPaid AS NVARCHAR(50)) AS OldValue,
                CAST(i.AdocPaid AS NVARCHAR(50)) AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND (i.AdocPaid != d.AdocPaid OR (i.AdocPaid IS NULL AND d.AdocPaid IS NOT NULL) OR (i.AdocPaid IS NOT NULL AND d.AdocPaid IS NULL))
            
            UNION ALL
            
            SELECT 
                'IsActive' AS ColumnName,
                CAST(d.IsActive AS NVARCHAR(10)) AS OldValue,
                CAST(i.IsActive AS NVARCHAR(10)) AS NewValue
            FROM inserted i
            INNER JOIN deleted d ON i.ClientId = d.ClientId
            WHERE i.ClientId = @RecordId AND i.IsActive != d.IsActive
            
            FOR JSON PATH
        );
        
        -- Only insert audit log if there are actual changes
        IF @ColumnChanges IS NOT NULL AND @ColumnChanges != '[]'
        BEGIN
            INSERT INTO dbo.AuditLog (
                TableName, RecordId, Operation, ColumnChanges, UserId, UserName
            )
            VALUES (
                @TableName, @RecordId, @Operation, @ColumnChanges, @UserId, @UserName
            );
        END
        
        FETCH NEXT FROM update_cursor INTO @RecordId;
    END
    
    CLOSE update_cursor;
    DEALLOCATE update_cursor;
END;

-- Create trigger for Client table DELETE operations
CREATE OR ALTER TRIGGER tr_Client_Delete_Audit
ON dbo.Client
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TableName NVARCHAR(100) = 'Client';
    DECLARE @Operation NVARCHAR(20) = 'DELETE';
    DECLARE @ColumnChanges NVARCHAR(MAX);
    DECLARE @RecordId NVARCHAR(50);
    DECLARE @UserId NVARCHAR(50) = SYSTEM_USER;
    DECLARE @UserName NVARCHAR(100) = SYSTEM_USER;
    
    -- Process each deleted record
    DECLARE delete_cursor CURSOR FOR
    SELECT ClientId FROM deleted;
    
    OPEN delete_cursor;
    FETCH NEXT FROM delete_cursor INTO @RecordId;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Build JSON for deleted values
        SELECT @ColumnChanges = (
            SELECT 
                'ClientCode' AS ColumnName,
                ClientCode AS OldValue,
                NULL AS NewValue
            FROM deleted WHERE ClientId = @RecordId
            FOR JSON PATH
        );
        
        -- Insert audit log
        INSERT INTO dbo.AuditLog (
            TableName, RecordId, Operation, ColumnChanges, UserId, UserName
        )
        VALUES (
            @TableName, @RecordId, @Operation, @ColumnChanges, @UserId, @UserName
        );
        
        FETCH NEXT FROM delete_cursor INTO @RecordId;
    END
    
    CLOSE delete_cursor;
    DEALLOCATE delete_cursor;
END;
