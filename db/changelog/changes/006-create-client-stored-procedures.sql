--liquibase formatted sql

--changeset account:006-create-client-stored-procedures
--comment Create Client stored procedures for CRUD operations

-- Insert Client stored procedure
CREATE OR ALTER PROCEDURE dbo.InsertClient
    @ClientName NVARCHAR(255),
    @FDDate DATE = NULL,
    @FDNumber NVARCHAR(50) = NULL,
    @CompanyName NVARCHAR(255) = NULL,
    @FDAmount DECIMAL(18,2) = NULL,
    @AmountPaid DECIMAL(18,2) = NULL,
    @OwnershipPer INT = NULL,
    @VPPPaid DECIMAL(18,2) = NULL,
    @NCLTPaid DECIMAL(18,2) = NULL,
    @Tenure INT = NULL,
    @IsNCLT BIT = NULL,
    @BankName NVARCHAR(255) = NULL,
    @BankBranch NVARCHAR(100) = NULL,
    @AccountNumber NVARCHAR(50) = NULL,
    @IFSCCode NVARCHAR(20) = NULL,
    @TallyEntry NVARCHAR(250) = NULL,
    @Previous_FDNumber NVARCHAR(50) = NULL,
    @ContactNumber NVARCHAR(20) = NULL,
    @Stat NVARCHAR(50) = NULL,
    @RemitterAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryAccountNo NVARCHAR(50) = NULL,
    @BeneficiaryName NVARCHAR(100) = NULL,
    @Address NVARCHAR(255) = NULL,
    @BatchId INT,
    @FamilyCode NVARCHAR(50) = NULL,
    @City NVARCHAR(100) = NULL,
    @NetPayable DECIMAL(18,2) = NULL,
    @AdocPaid DECIMAL(18,2) = NULL,
    @Email NVARCHAR(255) = NULL,
    @AltContactNumber NVARCHAR(20) = NULL,
    @NominiName NVARCHAR(255) = NULL,
    @Comment NVARCHAR(MAX) = NULL,
    @CreatedBy NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        INSERT INTO dbo.Client (
            ClientName, FDDate, FDNumber, CompanyName, FDAmount, AmountPaid, OwnershipPer,
            VPPPaid, NCLTPaid, Tenure, IsNCLT, BankName, BankBranch, AccountNumber,
            IFSCCode, TallyEntry, Previous_FDNumber, ContactNumber, Stat, RemitterAccountNo,
            BeneficiaryAccountNo, BeneficiaryName, Address, BatchId, FamilyCode, City,
            NetPayable, AdocPaid, Email, AltContactNumber, NominiName, Comment, CreatedBy
        )
        VALUES (
            @ClientName, @FDDate, @FDNumber, @CompanyName, @FDAmount, @AmountPaid, @OwnershipPer,
            @VPPPaid, @NCLTPaid, @Tenure, @IsNCLT, @BankName, @BankBranch, @AccountNumber,
            @IFSCCode, @TallyEntry, @Previous_FDNumber, @ContactNumber, @Stat, @RemitterAccountNo,
            @BeneficiaryAccountNo, @BeneficiaryName, @Address, @BatchId, @FamilyCode, @City,
            @NetPayable, @AdocPaid, @Email, @AltContactNumber, @NominiName, @Comment, @CreatedBy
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
    
     DECLARE @IsNCLT BIT;

  -- Get IsNCLT value from Configuration table
  SELECT @IsNCLT = CAST([Value] AS BIT)
  FROM Configuration 
  WHERE [Key] = 'IsNCLT';

  SELECT *,  -- MonthlyPayable_vpp
              ISNULL(CAST(
                  ROUND(
                      CASE
                          WHEN c.OwnershipPer = 0 THEN NULL
                          WHEN c.OwnershipPer = 40 THEN
                              (0.4 * c.FDAmount - c.VPPPaid) / c.Tenure
                          WHEN c.OwnershipPer = 100 AND @IsNCLT = 0 THEN
                              (c.FDAmount - c.AmountPaid) / c.Tenure
                          WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 THEN
                              CASE
                                  WHEN (0.4 * c.FDAmount - c.VPPPaid) > 0 THEN
                                      (0.4 * c.FDAmount - c.VPPPaid) / c.Tenure
                                  ELSE NULL
                              END
                          ELSE NULL
                      END, 0
                  ) AS DECIMAL(18,2)
              ), 0) AS MonthlyPayable_vpp,

              -- MonthlyPayable_nclt
              ISNULL(CAST(
                  ROUND(
                      CASE
                          WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * c.FDAmount - c.VPPPaid) > 0 THEN
                              (0.6 * c.FDAmount - c.NCLTPaid) / c.Tenure
                          WHEN c.OwnershipPer = 100 AND @IsNCLT = 1 AND (0.4 * c.FDAmount - c.VPPPaid) <= 0 THEN
                              (c.FDAmount - c.AmountPaid) / c.Tenure
                          ELSE NULL
                      END, 0
                  ) AS DECIMAL(18,2)
              ), 0) AS MonthlyPayable_nclt
  FROM dbo.Client AS c
  WHERE ClientId = @ClientId AND IsActive = 1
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
