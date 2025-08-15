# Kabinator Database - Liquibase Project (SQL Format)

This project contains Liquibase changelogs in SQL format for managing the Kabinator database schema and stored procedures.

## Database Configuration

- **Host**: MENCIUS
- **Port**: 1433
- **Database**: Account
- **Username**: sa
- **Password**: admin@123

## Project Structure

```
kabinator-database/
├── liquibase.properties          # Main Liquibase configuration
├── db/
│   └── changelog/
│       ├── db.changelog-master.sql           # Master changelog file (SQL format)
│       └── changes/
│           ├── 001-create-batch-tables.sql   # Batch and BatchStatus tables
│           ├── 002-create-client-table.sql   # Client table
│           ├── 003-create-user-role-permission-tables.sql  # User management tables
│           ├── 004-create-batch-details-tables.sql         # BatchDetails and SubBatchDetails
│           ├── 005-create-stored-procedures.sql            # All stored procedures
│           └── 006-insert-initial-data.sql                 # Initial data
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

### Tables

1. **Batch** - Manages batch information
2. **BatchStatus** - Defines batch status types
3. **Client** - Main client/FD information
4. **User** - User management
5. **Role** - User roles
6. **Permission** - System permissions
7. **RolePermission** - Role-permission mapping
8. **UserRole** - User-role mapping
9. **BatchDetails** - Detailed batch information
10. **SubBatchDetails** - Sub-batch details with status

### Stored Procedures

The project includes comprehensive stored procedures for:
- CRUD operations on all tables
- Pagination support for Client table
- Batch management operations
- User and role management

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

- **v1.0.0**: Initial database schema with all tables and stored procedures
- **v1.1.0**: Converted from XML to SQL format for better maintainability
