-- Liquibase Master Changelog File
-- This file includes all database changes for the Kabinator project

--liquibase formatted sql

-- Include all changelog files
--changeset kabinator:001-create-batch-tables
--comment Create Batch and BatchStatus tables
--include db/changelog/changes/001-create-batch-tables.sql

--changeset kabinator:002-create-client-table
--comment Create Client table with all columns and foreign key to Batch
--include db/changelog/changes/002-create-client-table.sql

--changeset kabinator:003-create-user-role-permission-tables
--comment Create User, Role, Permission, RolePermission, and UserRole tables
--include db/changelog/changes/003-create-user-role-permission-tables.sql

--changeset kabinator:004-create-batch-details-tables
--comment Create BatchDetails and SubBatchDetails tables
--include db/changelog/changes/004-create-batch-details-tables.sql

--changeset kabinator:005-create-client-stored-procedures
--comment Create Client stored procedures
--include db/changelog/changes/005-create-client-stored-procedures.sql

--changeset kabinator:006-create-user-stored-procedures
--comment Create User stored procedures
--include db/changelog/changes/006-create-user-stored-procedures.sql

--changeset kabinator:007-create-role-stored-procedures
--comment Create Role stored procedures
--include db/changelog/changes/007-create-role-stored-procedures.sql

--changeset kabinator:008-create-permission-stored-procedures
--comment Create Permission stored procedures
--include db/changelog/changes/008-create-permission-stored-procedures.sql

--changeset kabinator:009-create-rolepermission-stored-procedures
--comment Create RolePermission stored procedures
--include db/changelog/changes/009-create-rolepermission-stored-procedures.sql

--changeset kabinator:010-create-userrole-stored-procedures
--comment Create UserRole stored procedures
--include db/changelog/changes/010-create-userrole-stored-procedures.sql

--changeset kabinator:011-create-batch-stored-procedures
--comment Create Batch stored procedures
--include db/changelog/changes/011-create-batch-stored-procedures.sql

--changeset kabinator:012-create-batchdetails-stored-procedures
--comment Create BatchDetails stored procedures
--include db/changelog/changes/012-create-batchdetails-stored-procedures.sql

--changeset kabinator:013-create-subbatchdetails-stored-procedures
--comment Create SubBatchDetails stored procedures
--include db/changelog/changes/013-create-subbatchdetails-stored-procedures.sql

--changeset kabinator:014-create-batchstatus-stored-procedures
--comment Create BatchStatus stored procedures
--include db/changelog/changes/014-create-batchstatus-stored-procedures.sql

--changeset kabinator:015-insert-initial-data
--comment Insert initial data for BatchStatus table
--include db/changelog/changes/015-insert-initial-data.sql

--changeset kabinator:016-create-dashboard-statistics-stored-procedures
--comment Create Dashboard Statistics stored procedures
--include db/changelog/changes/016-create-dashboard-statistics-stored-procedures.sql

--changeset kabinator:017-create-subbatchclientmapping-table-and-procedures
--comment Create SubBatchClientMapping table and related stored procedures
--include db/changelog/changes/017-create-subbatchclientmapping-table-and-procedures.sql

--changeset kabinator:018-create-configuration-and-file-operation-tables
--comment Create Configuration, FileOperationStatus, FileOperation tables and related stored procedures
--include db/changelog/changes/018-create-configuration-and-file-operation-tables.sql

--changeset kabinator:019-update-operation-download-data-stored-procedure
--comment Update OperationDownloadData stored procedure to use FileOperationId parameter
--include db/changelog/changes/019-update-operation-download-data-stored-procedure.sql

--changeset kabinator:020-add-columns-to-client-table
--comment Add FamilyCode, City, NetPayable, and AdocPaid columns to Client table
--include db/changelog/changes/020-add-columns-to-client-table.sql

--changeset kabinator:021-update-client-stored-procedures
--comment Update Client stored procedures to include new columns (FamilyCode, City, NetPayable, AdocPaid)
--include db/changelog/changes/021-update-client-stored-procedures.sql

--changeset kabinator:022-remove-uploadedfiledata-column
--comment Remove UploadedFileData column from FileOperation table and update related stored procedures
--include db/changelog/changes/022-remove-uploadedfiledata-column.sql

--changeset kabinator:023-create-getconfigurationbykey-stored-procedure
--comment Create GetConfigurationByKey stored procedure
--include db/changelog/changes/023-create-getconfigurationbykey-stored-procedure.sql

--changeset kabinator:024-create-updateconfigurationbykey-stored-procedure
--comment Create UpdateConfigurationByKey stored procedure
--include db/changelog/changes/024-create-updateconfigurationbykey-stored-procedure.sql

--changeset kabinator:025-create-permissions-and-roles
--comment Create permissions and roles (admin and readonly) with appropriate permissions
--include db/changelog/changes/025-create-permissions-and-roles.sql

--changeset kabinator:026-create-client-payment-review-stored-procedure
--comment Create stored procedure to get client payment status data for review screen
--include db/changelog/changes/026-create-client-payment-review-stored-procedure.sql

--changeset kabinator:027-add-payment-status-table-and-column
--comment Create ClientPaymentStatus table and add Status column to SubBatchClientMapping with foreign key constraint
--include db/changelog/changes/027-add-payment-status-table-and-column.sql

--changeset kabinator:028-update-client-payment-after-review-procedure
--comment Create OperationClientPaymentFinalize stored procedure and ensure Completed status exists in FileOperationStatus
--include db/changelog/changes/028-new-changeset.sql

--changeset kabinator:029-create-operation-batch-creation-procedure
--comment Create OperationBatchCreation stored procedure for batch creation with sub-batch processing
--include db/changelog/changes/029-create-operation-batch-creation-procedure.sql

--changeset kabinator:030-update-stored-procedure-names-and-error-prefixes
--comment Update stored procedure names and add error message prefixes for API identification
--include db/changelog/changes/030-update-stored-procedure-names-and-error-prefixes.sql

--changeset kabinator:031-create-get-user-roles-procedure
--comment Create GetUserRoles stored procedure to retrieve active user roles
--include db/changelog/changes/031-create-get-user-roles-procedure.sql

--changeset kabinator:032-update-get-batch-details-by-pagination-procedure
--comment Update GetBatchDetailsByPagination stored procedure to add BatchId parameter and improve filtering
--include db/changelog/changes/032-update-get-batch-details-by-pagination-procedure.sql