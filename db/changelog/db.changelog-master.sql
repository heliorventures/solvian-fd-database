-- Liquibase Master Changelog File
-- This file includes all database changes for the Account database project

--liquibase formatted sql

-- Include all changelog files
--changeset account:001-create-batch-tables
--comment Create Batch and BatchStatus tables
--include db/changelog/changes/001-create-batch-tables.sql

--changeset account:002-create-client-table
--comment Create Client table with all columns
--include db/changelog/changes/002-create-client-table.sql

--changeset account:003-create-user-role-permission-tables
--comment Create User, Role, Permission, RolePermission, and UserRole tables
--include db/changelog/changes/003-create-user-role-permission-tables.sql

--changeset account:004-create-batch-details-tables
--comment Create BatchDetails and SubBatchDetails tables
--include db/changelog/changes/004-create-batch-details-tables.sql

--changeset account:005-create-additional-tables
--comment Create Configuration, FileOperation, ClientPaymentStatus, and SubBatchClientMapping tables
--include db/changelog/changes/005-create-additional-tables.sql

--changeset account:006-create-client-stored-procedures
--comment Create Client stored procedures for CRUD operations
--include db/changelog/changes/006-create-client-stored-procedures.sql

--changeset account:007-create-user-stored-procedures
--comment Create User stored procedures for CRUD operations
--include db/changelog/changes/007-create-user-stored-procedures.sql

--changeset account:008-create-batch-stored-procedures
--comment Create Batch and BatchStatus stored procedures
--include db/changelog/changes/008-create-batch-stored-procedures.sql

--changeset account:009-create-initial-data
--comment Insert initial data for system tables and default configuration
--include db/changelog/changes/009-create-initial-data.sql

--changeset account:010-create-batchdetails-stored-procedures
--comment Create BatchDetails stored procedures for CRUD operations
--include db/changelog/changes/010-create-batchdetails-stored-procedures.sql

--changeset account:011-create-subbatchdetails-stored-procedures
--comment Create SubBatchDetails stored procedures for CRUD operations
--include db/changelog/changes/011-create-subbatchdetails-stored-procedures.sql

--changeset account:012-create-role-permission-stored-procedures
--comment Create Role and Permission stored procedures for CRUD operations
--include db/changelog/changes/012-create-role-permission-stored-procedures.sql

--changeset account:013-create-operation-stored-procedures
--comment Create Operation stored procedures for batch creation, payment processing, and file operations
--include db/changelog/changes/013-create-operation-stored-procedures.sql

--changeset account:014-create-configuration-stored-procedures
--comment Create Configuration stored procedures for system settings management
--include db/changelog/changes/014-create-configuration-stored-procedures.sql

--changeset account:015-create-dashboard-statistics-stored-procedures
--comment Create Dashboard Statistics and reporting stored procedures
--include db/changelog/changes/015-create-dashboard-statistics-stored-procedures.sql

--changeset account:016-create-client-adocpaid-table
--comment Create ClientAdocPaid table to store AdocPaid amounts specific to clients
--include db/changelog/changes/016-create-client-adocpaid-table.sql

--changeset account:017-create-client-adocpaid-stored-procedures
--comment Create ClientAdocPaid stored procedures for insert and get operations
--include db/changelog/changes/017-create-client-adocpaid-stored-procedures.sql

--changeset account:018-create-auditlog-table
--comment Create AuditLog table to track changes across all tables using JSON format
--include db/changelog/changes/018-create-auditlog-table.sql

--changeset account:019-create-auditlog-stored-procedures
--comment Create AuditLog stored procedures for logging and retrieving audit information
--include db/changelog/changes/019-create-auditlog-stored-procedures.sql

--changeset account:020-create-client-audit-triggers
--comment Create triggers for Client table to automatically log changes to AuditLog
--include db/changelog/changes/020-create-client-audit-triggers.sql