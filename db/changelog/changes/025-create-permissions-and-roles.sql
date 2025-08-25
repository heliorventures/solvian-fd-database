--liquibase formatted sql

--changeset kabinator:025-create-permissions-and-roles
--comment Create permissions and roles (admin and readonly) with appropriate permissions

-- Insert Permissions
INSERT INTO dbo.Permission (PermissionName, IsActive, CreatedDate, CreatedBy)
VALUES 
    ('ViewConfiguration', 1, GETDATE(), 'SYSTEM'),
    ('ViewReport', 1, GETDATE(), 'SYSTEM'),
    ('ViewOperation', 1, GETDATE(), 'SYSTEM'),
    ('AddClient', 1, GETDATE(), 'SYSTEM'),
    ('EditClient', 1, GETDATE(), 'SYSTEM'),
    ('DeleteClient', 1, GETDATE(), 'SYSTEM'),
    ('GenerateBatch', 1, GETDATE(), 'SYSTEM'),
    ('DownloadFile', 1, GETDATE(), 'SYSTEM'),
    ('UploadFile', 1, GETDATE(), 'SYSTEM'),
    ('ConfigEdit', 1, GETDATE(), 'SYSTEM');

-- Insert Roles
INSERT INTO dbo.Role (RoleName, IsActive, CreatedDate, CreatedBy)
VALUES 
    ('Admin', 1, GETDATE(), 'SYSTEM'),
    ('ReadOnly', 1, GETDATE(), 'SYSTEM');

-- Get Role IDs
DECLARE @AdminRoleId INT = (SELECT RoleId FROM dbo.Role WHERE RoleName = 'Admin');
DECLARE @ReadOnlyRoleId INT = (SELECT RoleId FROM dbo.Role WHERE RoleName = 'ReadOnly');

-- Get Permission IDs
DECLARE @ViewConfigurationPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'ViewConfiguration');
DECLARE @ViewReportPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'ViewReport');
DECLARE @ViewOperationPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'ViewOperation');
DECLARE @AddClientPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'AddClient');
DECLARE @EditClientPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'EditClient');
DECLARE @DeleteClientPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'DeleteClient');
DECLARE @GenerateBatchPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'GenerateBatch');
DECLARE @DownloadFilePermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'DownloadFile');
DECLARE @UploadFilePermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'UploadFile');
DECLARE @ConfigEditPermissionId INT = (SELECT PermissionId FROM dbo.Permission WHERE PermissionName = 'ConfigEdit');

-- Assign ALL permissions to Admin role
INSERT INTO dbo.RolePermission (RoleId, PermissionId, IsActive, UpdatedDate, UpdatedBy)
VALUES 
    (@AdminRoleId, @ViewConfigurationPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @ViewReportPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @ViewOperationPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @AddClientPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @EditClientPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @DeleteClientPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @GenerateBatchPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @DownloadFilePermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @UploadFilePermissionId, 1, GETDATE(), 'SYSTEM'),
    (@AdminRoleId, @ConfigEditPermissionId, 1, GETDATE(), 'SYSTEM');

-- Assign READ-ONLY permissions to ReadOnly role (View permissions only)
INSERT INTO dbo.RolePermission (RoleId, PermissionId, IsActive, UpdatedDate, UpdatedBy)
VALUES 
    (@ReadOnlyRoleId, @ViewConfigurationPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@ReadOnlyRoleId, @ViewReportPermissionId, 1, GETDATE(), 'SYSTEM'),
    (@ReadOnlyRoleId, @ViewOperationPermissionId, 1, GETDATE(), 'SYSTEM');
