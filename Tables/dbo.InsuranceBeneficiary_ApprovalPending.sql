CREATE TABLE [dbo].[InsuranceBeneficiary_ApprovalPending] (
  [ID] [int] IDENTITY,
  [Tel2] [varchar](250) NULL,
  [Address1] [varchar](250) NULL,
  [StaffApprovalPendingID] [int] NULL,
  [InsuranceID] [int] NULL,
  [BeneficiaryID] [int] NOT NULL,
  [Area] [varchar](250) NULL,
  [Province] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [StaffID] [int] NULL,
  [Name] [varchar](250) NULL,
  [Relationship] [varchar](250) NULL,
  [IDno] [varchar](250) NULL,
  [Birthdate] [datetime] NULL,
  [Tel1] [varchar](250) NULL,
  [StaffInsuranceApprovalID] [int] NULL,
  [ApprovalStatus] [int] NULL,
  [UpdatedBy] [int] NULL,
  [Date] [datetime] NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO