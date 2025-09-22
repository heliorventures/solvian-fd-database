--liquibase formatted sql

--changeset account:002-create-client-table
--comment Create Client table for the Account database

CREATE TABLE dbo.Client (
    [ClientId] [int] IDENTITY(1,1) NOT NULL,
	[ClientName] [nvarchar](255) NULL,
	[FDDate] [date] NULL,
	[FDNumber] [nvarchar](50) NULL,
	[CompanyName] [nvarchar](255) NULL,
	[FDAmount] [decimal](18, 2) NULL,
	[AmountPaid] [decimal](18, 2) NULL,
	[OwnershipPer] [int] NULL,
	[VPPPaid] [decimal](18, 2) NULL,
	[NCLTPaid] [decimal](18, 2) NULL,
	[Tenure] [int] NULL,
	[IsNCLT] [bit] NULL,
	[BankName] [nvarchar](255) NULL,
	[BankBranch] [nvarchar](100) NULL,
	[AccountNumber] [nvarchar](50) NULL,
	[IFSCCode] [nvarchar](20) NULL,
	[TallyEntry] [nvarchar](250) NULL,
	[Previous_FDNumber] [nvarchar](50) NULL,
	[ContactNumber] [nvarchar](20) NULL,
	[Stat] [nvarchar](50) NULL,
	[RemitterAccountNo] [nvarchar](50) NULL,
	[BeneficiaryAccountNo] [nvarchar](50) NULL,
	[BeneficiaryName] [nvarchar](100) NULL,
	[Address] [nvarchar](255) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [nvarchar](50) NULL,
	[UpdatedDate] [datetime] NULL,
	[UpdatedBy] [nvarchar](50) NULL,
	[IsActive] [bit] NULL,
	[BatchId] [int] NOT NULL,
	[FamilyCode] [nvarchar](50) NULL,
	[City] [nvarchar](100) NULL,
	[NetPayable] [decimal](18, 2) NULL,
	[AdocPaid] [decimal](18, 2) NULL,
	[Email] [nvarchar](255) NULL,
	[AltContactNumber] [nvarchar](20) NULL,
	[NominiName] [nvarchar](255) NULL,
	[Comment] [nvarchar](max) NULL,
);

-- Create indexes for better performance
USE [Account]
GO

/****** Object:  Table [dbo].[Client]    Script Date: 21-09-2025 20:53:33 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Client](
	
PRIMARY KEY CLUSTERED 
(
	[ClientId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[Client] ADD  DEFAULT ((1)) FOR [BatchId]
GO

ALTER TABLE [dbo].[Client]  WITH CHECK ADD  CONSTRAINT [FK_Client_Batch] FOREIGN KEY([BatchId])
REFERENCES [dbo].[Batch] ([BatchId])
GO

ALTER TABLE [dbo].[Client] CHECK CONSTRAINT [FK_Client_Batch]
GO;
