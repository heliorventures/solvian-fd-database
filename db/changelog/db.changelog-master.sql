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

--changeset kabinator:005-create-stored-procedures
--comment Create all stored procedures for the database
--include db/changelog/changes/005-create-stored-procedures.sql

--changeset kabinator:006-insert-initial-data
--comment Insert initial data for BatchStatus table
--include db/changelog/changes/006-insert-initial-data.sql
