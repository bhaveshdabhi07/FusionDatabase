CREATE TABLE [dbo].[InsuranceBeneficiary] (
  [BeneficiaryID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [Name] [varchar](250) NULL,
  [Relationship] [varchar](250) NULL,
  [IDNo] [varchar](250) NULL,
  [Birthdate] [datetime] NULL,
  [Tel1] [varchar](250) NULL,
  [Tel2] [varchar](250) NULL,
  [Address1] [varchar](3000) NULL,
  [Area] [varchar](250) NULL,
  [Province] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [InsuranceID] [int] NULL,
  [IsMedicalAid] [bit] NULL DEFAULT (0),
  CONSTRAINT [PK_InsuranceBeneficiary] PRIMARY KEY CLUSTERED ([BeneficiaryID])
)
ON [PRIMARY]
GO