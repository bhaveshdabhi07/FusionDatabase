CREATE TABLE [dbo].[AccBankRecon] (
  [BankReconID] [int] IDENTITY,
  [DocType] [varchar](50) NULL,
  [DocNo] [int] NULL,
  [ReconDate] [datetime] NULL,
  [BankAccountID] [int] NULL,
  [UserID] [int] NULL
)
ON [PRIMARY]
GO