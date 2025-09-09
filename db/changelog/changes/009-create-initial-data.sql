--liquibase formatted sql

--changeset account:009-create-initial-data
--comment Insert initial data for BatchStatus, FileOperationStatus, ClientPaymentStatus, and default roles/permissions

-- Insert initial BatchStatus data
INSERT INTO dbo.BatchStatus (StatusName, Description, CreatedBy) VALUES
('Pending', 'Batch is pending processing', 'System'),
('Processing', 'Batch is currently being processed', 'System'),
('Completed', 'Batch processing completed successfully', 'System'),
('Failed', 'Batch processing failed', 'System'),
('Cancelled', 'Batch processing was cancelled', 'System');

-- Insert initial FileOperationStatus data
INSERT INTO dbo.FileOperationStatus (StatusName, Description, CreatedBy) VALUES
('Pending', 'File operation is pending', 'System'),
('Processing', 'File operation is in progress', 'System'),
('Completed', 'File operation completed successfully', 'System'),
('Failed', 'File operation failed', 'System'),
('Cancelled', 'File operation was cancelled', 'System');

-- Insert initial ClientPaymentStatus data
INSERT INTO dbo.ClientPaymentStatus (StatusName, Description, CreatedBy) VALUES
('Pending', 'Payment is pending', 'System'),
('Approved', 'Payment has been approved', 'System'),
('Rejected', 'Payment has been rejected', 'System'),
('Processed', 'Payment has been processed', 'System'),
('Failed', 'Payment processing failed', 'System');

-- Insert initial Permissions
INSERT INTO dbo.Permission (PermissionName, PermissionDescription, CreatedBy) VALUES
('UserManagement', 'Manage users and user accounts', 'System'),
('RoleManagement', 'Manage roles and permissions', 'System'),
('ClientManagement', 'Manage client information', 'System'),
('BatchManagement', 'Manage batch operations', 'System'),
('FileOperations', 'Perform file operations', 'System'),
('Reports', 'Access reports and analytics', 'System'),
('Configuration', 'Manage system configuration', 'System'),
('Dashboard', 'Access dashboard and statistics', 'System');

-- Insert initial Roles
INSERT INTO dbo.Role (RoleName, RoleDescription, CreatedBy) VALUES
('Administrator', 'Full system access with all permissions', 'System'),
('Manager', 'Management level access with most permissions', 'System'),
('Operator', 'Standard operational access', 'System'),
('ReadOnly', 'Read-only access to system data', 'System');

-- Insert Role-Permission mappings for Administrator role
INSERT INTO dbo.RolePermission (RoleId, PermissionId, CreatedBy)
SELECT r.RoleId, p.PermissionId, 'System'
FROM dbo.Role r, dbo.Permission p
WHERE r.RoleName = 'Administrator';

-- Insert Role-Permission mappings for Manager role
INSERT INTO dbo.RolePermission (RoleId, PermissionId, CreatedBy)
SELECT r.RoleId, p.PermissionId, 'System'
FROM dbo.Role r, dbo.Permission p
WHERE r.RoleName = 'Manager'
AND p.PermissionName IN ('ClientManagement', 'BatchManagement', 'FileOperations', 'Reports', 'Dashboard');

-- Insert Role-Permission mappings for Operator role
INSERT INTO dbo.RolePermission (RoleId, PermissionId, CreatedBy)
SELECT r.RoleId, p.PermissionId, 'System'
FROM dbo.Role r, dbo.Permission p
WHERE r.RoleName = 'Operator'
AND p.PermissionName IN ('ClientManagement', 'BatchManagement', 'FileOperations', 'Dashboard');

-- Insert Role-Permission mappings for ReadOnly role
INSERT INTO dbo.RolePermission (RoleId, PermissionId, CreatedBy)
SELECT r.RoleId, p.PermissionId, 'System'
FROM dbo.Role r, dbo.Permission p
WHERE r.RoleName = 'ReadOnly'
AND p.PermissionName IN ('Reports', 'Dashboard');

-- Insert default admin user
INSERT INTO dbo.[User] (Username, PasswordHash, FirstName, LastName, Email, CreatedBy) VALUES
('admin', 'AQAAAAEAACcQAAAAEHashExample123456789', 'System', 'Administrator', 'admin@system.com', 'System');

-- Assign Administrator role to admin user
INSERT INTO dbo.UserRole (UserId, RoleId, CreatedBy)
SELECT u.UserId, r.RoleId, 'System'
FROM dbo.[User] u, dbo.Role r
WHERE u.Username = 'admin' AND r.RoleName = 'Administrator';

-- Insert default configuration values
INSERT INTO dbo.Configuration (ConfigKey, ConfigValue, Description, CreatedBy) VALUES
('SystemName', 'Account Management System', 'Name of the system', 'System'),
('MaxFileSize', '10485760', 'Maximum file size in bytes (10MB)', 'System'),
('AllowedFileTypes', '.csv,.xlsx,.xls', 'Comma-separated list of allowed file types', 'System'),
('DefaultPageSize', '10', 'Default number of records per page', 'System'),
('SessionTimeout', '30', 'Session timeout in minutes', 'System');
