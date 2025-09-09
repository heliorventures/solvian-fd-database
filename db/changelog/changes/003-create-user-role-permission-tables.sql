--liquibase formatted sql

--changeset account:003-create-user-role-permission-tables
--comment Create User, Role, Permission, RolePermission, and UserRole tables

-- Create Permission table first
CREATE TABLE dbo.Permission (
    PermissionId INT IDENTITY(1,1) PRIMARY KEY,
    PermissionName NVARCHAR(100) NOT NULL UNIQUE,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create Role table
CREATE TABLE dbo.Role (
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create User table
CREATE TABLE dbo.[User] (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    UserName NVARCHAR(50) NOT NULL UNIQUE,
    Password NVARCHAR(255) NOT NULL,
    EmailId NVARCHAR(100) NOT NULL UNIQUE,
    ContactNumber NVARCHAR(20) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create RolePermission junction table
CREATE TABLE dbo.RolePermission (
    RolePermissionId INT IDENTITY(1,1) PRIMARY KEY,
    RoleId INT NOT NULL,
    PermissionId INT NOT NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    CONSTRAINT FK_RolePermission_Role FOREIGN KEY (RoleId) REFERENCES dbo.Role(RoleId),
    CONSTRAINT FK_RolePermission_Permission FOREIGN KEY (PermissionId) REFERENCES dbo.Permission(PermissionId),
    CONSTRAINT UK_RolePermission_Role_Permission UNIQUE (RoleId, PermissionId)
);

-- Create UserRole junction table
CREATE TABLE dbo.UserRole (
    UserRoleId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    RoleId INT NOT NULL,
    CreatedDate DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CreatedBy NVARCHAR(50) NOT NULL,
    CONSTRAINT FK_UserRole_User FOREIGN KEY (UserId) REFERENCES dbo.[User](UserId),
    CONSTRAINT FK_UserRole_Role FOREIGN KEY (RoleId) REFERENCES dbo.Role(RoleId),
    CONSTRAINT UK_UserRole_User_Role UNIQUE (UserId, RoleId)
);

-- Create indexes for better performance
CREATE INDEX IX_User_Username ON dbo.[User](Username);
CREATE INDEX IX_User_Email ON dbo.[User](Email);
CREATE INDEX IX_User_IsActive ON dbo.[User](IsActive);
CREATE INDEX IX_Role_RoleName ON dbo.Role(RoleName);
CREATE INDEX IX_Permission_PermissionName ON dbo.Permission(PermissionName);
CREATE INDEX IX_RolePermission_RoleId ON dbo.RolePermission(RoleId);
CREATE INDEX IX_RolePermission_PermissionId ON dbo.RolePermission(PermissionId);
CREATE INDEX IX_UserRole_UserId ON dbo.UserRole(UserId);
CREATE INDEX IX_UserRole_RoleId ON dbo.UserRole(RoleId);
