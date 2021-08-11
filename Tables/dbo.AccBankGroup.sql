CREATE TABLE [dbo].[AccBankGroup] (
  [BankGroupID] [bigint] IDENTITY,
  [DocType] [varchar](50) NULL,
  [DocNo] [bigint] NULL,
  [GroupDate] [datetime] NULL,
  [BankAccountID] [int] NULL,
  [UserID] [int] NULL,
  [GroupKey] [varchar](255) NULL,
  [GroupReference] [varchar](500) NULL,
  CONSTRAINT [PK_AccBankGroup] PRIMARY KEY CLUSTERED ([BankGroupID])
)
ON [PRIMARY]
GO