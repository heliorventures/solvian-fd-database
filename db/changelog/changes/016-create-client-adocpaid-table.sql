--liquibase formatted sql

--changeset account:016-create-client-adocpaid-table
--comment Create ClientAdocPaid table to store AdocPaid amounts specific to clients

CREATE TABLE dbo.ClientAdocPaid (
    ClientAdocPaidId INT IDENTITY(1,1) PRIMARY KEY,
    ClientId INT NOT NULL,
    AdocPaid DECIMAL(18,2) NOT NULL,
    Comment NVARCHAR(1000) NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    CONSTRAINT FK_ClientAdocPaid_Client FOREIGN KEY (ClientId) REFERENCES dbo.Client(ClientId)
);

-- Create indexes for better performance
CREATE INDEX IX_ClientAdocPaid_ClientId ON dbo.ClientAdocPaid(ClientId);
CREATE INDEX IX_ClientAdocPaid_CreatedDate ON dbo.ClientAdocPaid(CreatedDate);
CREATE INDEX IX_ClientAdocPaid_CreatedBy ON dbo.ClientAdocPaid(CreatedBy);
