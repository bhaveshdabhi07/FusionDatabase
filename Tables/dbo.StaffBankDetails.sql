CREATE TABLE [dbo].[StaffBankDetails] (
  [BankDetailID] [int] IDENTITY,
  [StaffDetailID] [int] NOT NULL,
  [BankID] [int] NULL,
  [AccountHolderName] [nvarchar](max) NULL,
  [AccountNumber] [nvarchar](100) NULL,
  [AccountTypeID] [int] NULL,
  [Branch] [nvarchar](max) NULL,
  [BrandCode] [nvarchar](100) NULL,
  [IsAgreement] [bit] NULL,
  [SwiftCode] [varchar](100) NULL,
  [IBANNumber] [varchar](100) NULL,
  [DateChanged] [datetime] NULL,
  [ChangedBy] [int] NULL,
  CONSTRAINT [PK_StaffBankDetails] PRIMARY KEY CLUSTERED ([BankDetailID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO