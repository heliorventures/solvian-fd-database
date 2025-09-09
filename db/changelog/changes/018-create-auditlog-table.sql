--liquibase formatted sql

--changeset account:018-create-auditlog-table
--comment Create AuditLog table to track changes across all tables using JSON format

CREATE TABLE dbo.AuditLog (
    AuditLogId BIGINT IDENTITY(1,1) PRIMARY KEY,
    TableName NVARCHAR(100) NOT NULL,
    RecordId NVARCHAR(50) NOT NULL, -- Primary key value of the changed record
    Operation NVARCHAR(20) NOT NULL, -- INSERT, UPDATE, DELETE
    ColumnChanges NVARCHAR(MAX) NOT NULL, -- JSON format: [{"ColumnName": "ClientName", "OldValue": "Old Name", "NewValue": "New Name"}]
    UserId NVARCHAR(50) NULL, -- User who made the change
    UserName NVARCHAR(100) NULL, -- User name for easier reading
    IPAddress NVARCHAR(45) NULL, -- IP address of the user
    UserAgent NVARCHAR(500) NULL, -- Browser/client information
    SessionId NVARCHAR(100) NULL, -- Session identifier
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    AdditionalInfo NVARCHAR(MAX) NULL -- Additional context information in JSON format
);

-- Create indexes for better performance
CREATE INDEX IX_AuditLog_TableName ON dbo.AuditLog(TableName);
CREATE INDEX IX_AuditLog_RecordId ON dbo.AuditLog(RecordId);
CREATE INDEX IX_AuditLog_Operation ON dbo.AuditLog(Operation);
CREATE INDEX IX_AuditLog_UserId ON dbo.AuditLog(UserId);
CREATE INDEX IX_AuditLog_CreatedDate ON dbo.AuditLog(CreatedDate);
CREATE INDEX IX_AuditLog_TableName_RecordId ON dbo.AuditLog(TableName, RecordId);
CREATE INDEX IX_AuditLog_TableName_CreatedDate ON dbo.AuditLog(TableName, CreatedDate);
