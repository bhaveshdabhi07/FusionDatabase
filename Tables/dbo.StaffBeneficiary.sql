CREATE TABLE [dbo].[StaffBeneficiary] (
  [BeneficiaryID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Name] [varchar](250) NULL,
  [Relationship] [varchar](250) NULL,
  [IDno] [varchar](250) NULL,
  [Birthdate] [datetime] NULL,
  [Tel1] [varchar](250) NULL,
  [Tel2] [varchar](250) NULL,
  [Address1] [varchar](250) NULL,
  [Area] [varchar](250) NULL,
  [Province] [varchar](250) NULL,
  [Country] [varchar](250) NULL
)
ON [PRIMARY]
GO