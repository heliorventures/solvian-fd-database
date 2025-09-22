--liquibase formatted sql

--changeset account:020-create-client-audit-trigger
--comment Create trigger to audit changes in important Client table fields

CREATE TRIGGER dbo.tr_Client_Audit
ON dbo.Client
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Only proceed if there are rows affected
    IF NOT EXISTS (SELECT 1 FROM inserted) OR NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;
    
    -- Check each updated row
    INSERT INTO dbo.AuditLog (
        TableName,
        RecordId,
        Operation,
        ColumnChanges,
        UserId,
        UserName,
        CreatedDate
    )
    SELECT 
        'Client' as TableName,
        CAST(i.ClientId AS NVARCHAR(50)) as RecordId,
        'UPDATE' as Operation,
        (
            SELECT 
                -- Build JSON array of changed fields
                CASE 
                    WHEN COUNT(*) > 0 THEN '[' + 
                        STRING_AGG(
                            '{"ColumnName":"' + ColumnName + 
                            '","OldValue":"' + ISNULL(CAST(OldValue AS NVARCHAR(MAX)), 'NULL') + 
                            '","NewValue":"' + ISNULL(CAST(NewValue AS NVARCHAR(MAX)), 'NULL') + '"}', 
                            ','
                        ) + ']'
                    ELSE NULL
                END
            FROM (
                -- FDNumber
                SELECT 'FDNumber' as ColumnName, d.FDNumber as OldValue, i.FDNumber as NewValue
                WHERE ISNULL(d.FDNumber, '') != ISNULL(i.FDNumber, '')
                
                UNION ALL
                
                -- FDAmount
                SELECT 'FDAmount' as ColumnName, CAST(d.FDAmount AS NVARCHAR(MAX)) as OldValue, CAST(i.FDAmount AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.FDAmount, 0) != ISNULL(i.FDAmount, 0)
                
                UNION ALL
                
                -- AmountPaid
                SELECT 'AmountPaid' as ColumnName, CAST(d.AmountPaid AS NVARCHAR(MAX)) as OldValue, CAST(i.AmountPaid AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.AmountPaid, 0) != ISNULL(i.AmountPaid, 0)
                
                UNION ALL
                
                -- OwnershipPer
                SELECT 'OwnershipPer' as ColumnName, CAST(d.OwnershipPer AS NVARCHAR(MAX)) as OldValue, CAST(i.OwnershipPer AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.OwnershipPer, 0) != ISNULL(i.OwnershipPer, 0)
                
                UNION ALL
                
                -- VPPPaid
                SELECT 'VPPPaid' as ColumnName, CAST(d.VPPPaid AS NVARCHAR(MAX)) as OldValue, CAST(i.VPPPaid AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.VPPPaid, 0) != ISNULL(i.VPPPaid, 0)
                
                UNION ALL
                
                -- NCLTPaid
                SELECT 'NCLTPaid' as ColumnName, CAST(d.NCLTPaid AS NVARCHAR(MAX)) as OldValue, CAST(i.NCLTPaid AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.NCLTPaid, 0) != ISNULL(i.NCLTPaid, 0)
                
                UNION ALL
                
                -- Tenure
                SELECT 'Tenure' as ColumnName, CAST(d.Tenure AS NVARCHAR(MAX)) as OldValue, CAST(i.Tenure AS NVARCHAR(MAX)) as NewValue
                WHERE ISNULL(d.Tenure, 0) != ISNULL(i.Tenure, 0)
                
            ) changes
        ) as ColumnChanges,
        i.UpdatedBy as UserId,
        i.UpdatedBy as UserName, -- You can enhance this by joining with a User table if available
        GETUTCDATE() as CreatedDate
    FROM inserted i
    INNER JOIN deleted d ON i.ClientId = d.ClientId
    WHERE 
        -- Only insert audit record if at least one monitored field has changed
        (
            ISNULL(d.FDNumber, '') != ISNULL(i.FDNumber, '') OR
            ISNULL(d.FDAmount, 0) != ISNULL(i.FDAmount, 0) OR
            ISNULL(d.AmountPaid, 0) != ISNULL(i.AmountPaid, 0) OR
            ISNULL(d.OwnershipPer, 0) != ISNULL(i.OwnershipPer, 0) OR
            ISNULL(d.VPPPaid, 0) != ISNULL(i.VPPPaid, 0) OR
            ISNULL(d.NCLTPaid, 0) != ISNULL(i.NCLTPaid, 0) OR
            ISNULL(d.Tenure, 0) != ISNULL(i.Tenure, 0)
        );
END;
GO
