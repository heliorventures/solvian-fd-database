--liquibase formatted sql

--changeset kabinator:003-create-user-role-permission-tables
--comment Create User, Role, Permission, RolePermission, and UserRole tables

-- Create User table
CREATE TABLE dbo.[User] (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    UserName NVARCHAR(50) NULL,
    [Password] NVARCHAR(256) NULL,
    EmailId NVARCHAR(100) NULL,
    ContactNumber NVARCHAR(20) NULL,
    IsActive BIT NULL,
    CreatedDate DATETIME NULL,
    CreatedBy NVARCHAR(50) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create Role table
CREATE TABLE dbo.Role (
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NULL,
    IsActive BIT NULL,
    CreatedDate DATETIME NULL,
    CreatedBy NVARCHAR(50) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create Permission table
CREATE TABLE dbo.Permission (
    PermissionId INT IDENTITY(1,1) PRIMARY KEY,
    PermissionName NVARCHAR(100) NULL,
    IsActive BIT NULL,
    CreatedDate DATETIME NULL,
    CreatedBy NVARCHAR(50) NULL,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create RolePermission table
CREATE TABLE dbo.RolePermission (
    RolePermissionId INT IDENTITY(1,1) PRIMARY KEY,
    RoleId INT NOT NULL,
    PermissionId INT NOT NULL,
    IsActive BIT DEFAULT 1,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Create UserRole table
CREATE TABLE dbo.UserRole (
    UserRoleId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    RoleId INT NOT NULL,
    IsActive BIT DEFAULT 1,
    UpdatedDate DATETIME NULL,
    UpdatedBy NVARCHAR(50) NULL
);

-- Add foreign key constraints
ALTER TABLE dbo.RolePermission
ADD CONSTRAINT FK_RolePermission_Role 
FOREIGN KEY (RoleId) REFERENCES dbo.Role(RoleId);

ALTER TABLE dbo.RolePermission
ADD CONSTRAINT FK_RolePermission_Permission 
FOREIGN KEY (PermissionId) REFERENCES dbo.Permission(PermissionId);

ALTER TABLE dbo.UserRole
ADD CONSTRAINT FK_UserRole_User 
FOREIGN KEY (UserId) REFERENCES dbo.[User](UserId);

ALTER TABLE dbo.UserRole
ADD CONSTRAINT FK_UserRole_Role 
FOREIGN KEY (RoleId) REFERENCES dbo.Role(RoleId);
