--liquibase formatted sql

--changeset account:006-create-client-stored-procedures
--comment Create Client stored procedures for CRUD operations

-- Insert Client stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertClient
    @ClientCode NVARCHAR(20),
    @ClientName NVARCHAR(100),
    @ContactPerson NVARCHAR(100) = NULL,
    @Email NVARCHAR(100) = NULL,
    @Phone NVARCHAR(20) = NULL,
    @AltContactNumber NVARCHAR(20) = NULL,
    @Address NVARCHAR(500) = NULL,
    @City NVARCHAR(50) = NULL,
    @State NVARCHAR(50) = NULL,
    @PostalCode NVARCHAR(20) = NULL,
    @Country NVARCHAR(50) = NULL,
    @FamilyCode NVARCHAR(20) = NULL,
    @NetPayable DECIMAL(18,2) = NULL,
    @AdocPaid DECIMAL(18,2) = NULL,
    @NominiName NVARCHAR(100) = NULL,
    @Comment NVARCHAR(1000) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Client (
            ClientCode, ClientName, ContactPerson, Email, Phone, AltContactNumber,
            Address, City, State, PostalCode, Country, FamilyCode, NetPayable,
            AdocPaid, NominiName, Comment, CreatedBy
        )
        VALUES (
            @ClientCode, @ClientName, @ContactPerson, @Email, @Phone, @AltContactNumber,
            @Address, @City, @State, @PostalCode, @Country, @FamilyCode, @NetPayable,
            @AdocPaid, @NominiName, @Comment, @CreatedBy
        );
        
        SELECT SCOPE_IDENTITY() AS ClientId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Update Client stored procedure
CREATE OR ALTER PROCEDURE dbo.UpdateClient
    @ClientId INT,
    @ClientCode NVARCHAR(20),
    @ClientName NVARCHAR(100),
    @ContactPerson NVARCHAR(100) = NULL,
    @Email NVARCHAR(100) = NULL,
    @Phone NVARCHAR(20) = NULL,
    @AltContactNumber NVARCHAR(20) = NULL,
    @Address NVARCHAR(500) = NULL,
    @City NVARCHAR(50) = NULL,
    @State NVARCHAR(50) = NULL,
    @PostalCode NVARCHAR(20) = NULL,
    @Country NVARCHAR(50) = NULL,
    @FamilyCode NVARCHAR(20) = NULL,
    @NetPayable DECIMAL(18,2) = NULL,
    @AdocPaid DECIMAL(18,2) = NULL,
    @NominiName NVARCHAR(100) = NULL,
    @Comment NVARCHAR(1000) = NULL,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Client SET
            ClientCode = @ClientCode,
            ClientName = @ClientName,
            ContactPerson = @ContactPerson,
            Email = @Email,
            Phone = @Phone,
            AltContactNumber = @AltContactNumber,
            Address = @Address,
            City = @City,
            State = @State,
            PostalCode = @PostalCode,
            Country = @Country,
            FamilyCode = @FamilyCode,
            NetPayable = @NetPayable,
            AdocPaid = @AdocPaid,
            NominiName = @NominiName,
            Comment = @Comment,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE ClientId = @ClientId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;

-- Get Client by ID stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientByClientId
    @ClientId INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        ClientId, ClientCode, ClientName, ContactPerson, Email, Phone, AltContactNumber,
        Address, City, State, PostalCode, Country, FamilyCode, NetPayable,
        AdocPaid, NominiName, Comment, IsActive, CreatedDate, CreatedBy,
        ModifiedDate, ModifiedBy
    FROM dbo.Client
    WHERE ClientId = @ClientId AND IsActive = 1;
END;

-- Get Clients with pagination stored procedure
CREATE OR ALTER PROCEDURE dbo.GetClientByPagination
    @PageNumber INT = 1,
    @PageSize INT = 10,
    @SortColumn NVARCHAR(50) = 'ClientName',
    @SortDirection NVARCHAR(4) = 'ASC',
    @SearchTerm NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;
    
    WITH FilteredClients AS (
        SELECT 
            ClientId, ClientCode, ClientName, ContactPerson, Email, Phone, AltContactNumber,
            Address, City, State, PostalCode, Country, FamilyCode, NetPayable,
            AdocPaid, NominiName, Comment, IsActive, CreatedDate, CreatedBy,
            ModifiedDate, ModifiedBy,
            ROW_NUMBER() OVER (
                ORDER BY 
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'ASC' THEN ClientName END ASC,
                    CASE WHEN @SortColumn = 'ClientName' AND @SortDirection = 'DESC' THEN ClientName END DESC,
                    CASE WHEN @SortColumn = 'ClientCode' AND @SortDirection = 'ASC' THEN ClientCode END ASC,
                    CASE WHEN @SortColumn = 'ClientCode' AND @SortDirection = 'DESC' THEN ClientCode END DESC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'ASC' THEN CreatedDate END ASC,
                    CASE WHEN @SortColumn = 'CreatedDate' AND @SortDirection = 'DESC' THEN CreatedDate END DESC
            ) AS RowNum
        FROM dbo.Client
        WHERE IsActive = 1
        AND (@SearchTerm IS NULL OR 
             ClientName LIKE '%' + @SearchTerm + '%' OR 
             ClientCode LIKE '%' + @SearchTerm + '%' OR
             Email LIKE '%' + @SearchTerm + '%')
    )
    SELECT 
        ClientId, ClientCode, ClientName, ContactPerson, Email, Phone, AltContactNumber,
        Address, City, State, PostalCode, Country, FamilyCode, NetPayable,
        AdocPaid, NominiName, Comment, IsActive, CreatedDate, CreatedBy,
        ModifiedDate, ModifiedBy
    FROM FilteredClients
    WHERE RowNum > @Offset AND RowNum <= @Offset + @PageSize;
    
    -- Return total count
    SELECT COUNT(*) AS TotalRecords
    FROM dbo.Client
    WHERE IsActive = 1
    AND (@SearchTerm IS NULL OR 
         ClientName LIKE '%' + @SearchTerm + '%' OR 
         ClientCode LIKE '%' + @SearchTerm + '%' OR
         Email LIKE '%' + @SearchTerm + '%');
END;

-- Delete Client stored procedure (soft delete)
CREATE OR ALTER PROCEDURE dbo.DeleteClient
    @ClientId INT,
    @ModifiedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        UPDATE dbo.Client SET
            IsActive = 0,
            ModifiedDate = GETUTCDATE(),
            ModifiedBy = @ModifiedBy
        WHERE ClientId = @ClientId;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
