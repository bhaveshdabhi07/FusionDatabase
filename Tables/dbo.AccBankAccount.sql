CREATE TABLE [dbo].[AccBankAccount] (
  [BankAccountID] [int] IDENTITY,
  [AccName] [varchar](100) NULL,
  [OpeningBal] [money] NULL,
  [OBDate] [datetime] NULL,
  [AccountNo] [varchar](100) NULL,
  [Branch] [varchar](100) NULL,
  [Bank] [varchar](100) NULL,
  [BranchCode] [varchar](100) NULL,
  [AccountType] [varchar](100) NULL,
  [isDefault] [bit] NULL,
  [Currency] [int] NULL,
  [Descr] [varchar](100) NULL,
  [GLCodeID] [int] NULL,
  [DivisionID] [int] NULL,
  [IsPOSTill] [bit] NULL,
  [MasterBankAccountID] [int] NULL,
  CONSTRAINT [PK_AccBankAccount] PRIMARY KEY CLUSTERED ([BankAccountID])
)
ON [PRIMARY]
GO