# Account Database - Liquibase Project (SQL Format)

This project contains Liquibase changelogs in SQL format for managing the Account database schema and stored procedures.

## Database Configuration

- **Host**: MENCIUS
- **Port**: 1433
- **Database**: Account
- **Username**: sa
- **Password**: admin@123

## Project Structure

```
account-database/
├── liquibase.properties          # Main Liquibase configuration
├── db/
│   └── changelog/
│       ├── db.changelog-master.sql           # Master changelog file (SQL format)
│       └── changes/
│           ├── 001-create-batch-tables.sql   # Batch and BatchStatus tables
│           ├── 002-create-client-table.sql   # Client table
│           ├── 003-create-user-role-permission-tables.sql  # User management tables
│           ├── 004-create-batch-details-tables.sql         # BatchDetails and SubBatchDetails
│           ├── 005-create-additional-tables.sql            # Configuration, FileOperation, etc.
│           ├── 006-create-client-stored-procedures.sql     # Client stored procedures
│           ├── 007-create-user-stored-procedures.sql       # User stored procedures
│           ├── 008-create-batch-stored-procedures.sql      # Batch stored procedures
│           └── 009-create-initial-data.sql                 # Initial data
└── lib/                          # Database drivers (create this directory)
```

## Prerequisites

1. **Java**: Ensure you have Java 8 or higher installed
2. **Liquibase**: Download Liquibase from https://www.liquibase.org/download
3. **SQL Server JDBC Driver**: Download `sqljdbc4.jar` or `mssql-jdbc.jar` and place it in the `lib/` directory

## Setup Instructions

### 1. Create lib directory and add JDBC driver

```bash
mkdir lib
# Download and place sqljdbc4.jar or mssql-jdbc.jar in the lib directory
```

### 2. Verify Liquibase installation

```bash
liquibase --version
```

### 3. Test database connection

```bash
liquibase status
```

## Usage

### Apply all changes to database

```bash
liquibase update
```

### Generate SQL script without executing

```bash
liquibase updateSQL
```

### Rollback to a specific tag

```bash
liquibase rollback <tag_name>
```

### Check current status

```bash
liquibase status
```

### Generate documentation

```bash
liquibase dbDoc docs/
```

## SQL Format Benefits

This project uses Liquibase SQL format instead of XML, which provides:

- ✅ **Native SQL syntax** - No need to learn XML structure
- ✅ **Better readability** - SQL is more familiar to database developers
- ✅ **Easier maintenance** - Direct SQL statements are easier to modify
- ✅ **IDE support** - Better syntax highlighting and IntelliSense
- ✅ **Version control friendly** - SQL diffs are more readable than XML

## Database Schema

### Core Tables

1. **Batch** - Manages batch information and processing
2. **BatchStatus** - Defines batch status types (Pending, Processing, Completed, Failed, Cancelled)
3. **Client** - Main client information with contact details and financial data
4. **User** - User management and authentication
5. **Role** - User roles (Administrator, Manager, Operator, ReadOnly)
6. **Permission** - System permissions for access control
7. **RolePermission** - Role-permission mapping
8. **UserRole** - User-role mapping

### Operational Tables

9. **BatchDetails** - Detailed batch information
10. **SubBatchDetails** - Sub-batch details with status tracking
11. **SubBatchClientMapping** - Mapping between sub-batches and clients
12. **ClientPaymentStatus** - Payment status definitions
13. **FileOperation** - File processing operations
14. **FileOperationStatus** - File operation status definitions
15. **Configuration** - System configuration settings

### Master Data Tables

16. **Master$** - Master data table for imported data
17. **MasterData_02082025** - Specific master data table

### Stored Procedures (Organized by Entity)

The project includes comprehensive stored procedures organized in separate files:

#### Client Procedures (`006-create-client-stored-procedures.sql`)
- `InsertClient` - Create new client records
- `UpdateClient` - Update existing client information
- `DeleteClient` - Soft delete client records
- `GetClientByClientId` - Retrieve client by ID
- `GetClientByPagination` - Paginated client listing with sorting and search

#### User Procedures (`007-create-user-stored-procedures.sql`)
- `InsertUser` - Create new user accounts
- `UpdateUser` - Update user information
- `DeleteUser` - Soft delete user accounts
- `GetUserById` - Retrieve user by ID
- `GetUserByUsername` - Retrieve user by username
- `GetUsers` - List all active users
- `UpdateUserLastLogin` - Update user's last login date

#### Batch Procedures (`008-create-batch-stored-procedures.sql`)
- `InsertBatch` - Create new batches
- `UpdateBatch` - Update batch information
- `GetBatch` - Retrieve batch by ID with status information
- `GetBatches` - List all batches with status
- `DeleteBatch` - Delete batches
- `InsertBatchStatus` - Create new batch statuses
- `GetBatchStatus` - Retrieve all active batch statuses

## Initial Data

The system comes pre-configured with:

### Default Status Values
- **BatchStatus**: Pending, Processing, Completed, Failed, Cancelled
- **FileOperationStatus**: Pending, Processing, Completed, Failed, Cancelled
- **ClientPaymentStatus**: Pending, Approved, Rejected, Processed, Failed

### Default Roles and Permissions
- **Administrator**: Full system access
- **Manager**: Management level access
- **Operator**: Standard operational access
- **ReadOnly**: Read-only access

### Default User
- **Username**: admin
- **Role**: Administrator
- **Email**: admin@system.com

### System Configuration
- System name and settings
- File upload limits and allowed types
- Default pagination settings
- Session timeout configuration

## Change Management

### Adding new changes

1. Create a new changelog file in `db/changelog/changes/`
2. Add the include statement to `db.changelog-master.sql`
3. Follow the naming convention: `XXX-description.sql`
4. Use the SQL format with `--liquibase formatted sql` header

### SQL Format Syntax

```sql
--liquibase formatted sql

--changeset author:change-id
--comment Description of the change

-- Your SQL statements here
CREATE TABLE dbo.Example (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL
);
```

### Best Practices

- Always include meaningful comments in changelog files
- Use descriptive changeSet IDs
- Test changes in a development environment first
- Use rollback tags for major releases
- Keep SQL statements simple and readable
- Organize stored procedures by entity for better maintainability

## Troubleshooting

### Common Issues

1. **Connection refused**: Verify database server is running and accessible
2. **Driver not found**: Ensure JDBC driver is in the lib directory
3. **Permission denied**: Check database user permissions
4. **SQL syntax errors**: Verify SQL statements are valid for SQL Server

### Logs

Liquibase logs are typically written to the console. For more detailed logging, you can add:

```properties
# Add to liquibase.properties
logLevel=DEBUG
```

## Support

For issues related to:
- Database connectivity: Check SQL Server configuration
- Liquibase execution: Review changelog syntax and dependencies
- Schema changes: Ensure proper foreign key relationships
- SQL format: Refer to Liquibase SQL format documentation

## Version History

- **v2.0.0**: Complete rewrite for Account database with comprehensive schema
- **v2.1.0**: Added user management and role-based access control
- **v2.2.0**: Enhanced batch processing and file operations
- **v2.3.0**: Added client payment tracking and configuration management