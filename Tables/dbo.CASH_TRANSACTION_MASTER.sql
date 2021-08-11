CREATE TABLE [dbo].[CASH_TRANSACTION_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DivisionId] [int] NULL,
  [BankAccountId] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [LastEditedBy] [int] NULL,
  [LastEditedDate] [int] NULL,
  [IsComplete] [bit] NULL,
  [TransNotes] [varchar](1000) NULL,
  [SingleTransaction] [bit] NULL,
  [EntityID] [bigint] NULL,
  [ProjectID] [bigint] NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [Archived] [bit] NULL,
  CONSTRAINT [PK_CASH_TRANSACTION_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_CASH_TRANSACTION_MASTER_Archived]
  ON [dbo].[CASH_TRANSACTION_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CASH_TRANSACTION_MASTER_BankAccountID]
  ON [dbo].[CASH_TRANSACTION_MASTER] ([BankAccountId])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CASH_TRANSACTION_MASTER_EntityID]
  ON [dbo].[CASH_TRANSACTION_MASTER] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CASH_TRANSACTION_MASTER_IsComplete]
  ON [dbo].[CASH_TRANSACTION_MASTER] ([IsComplete])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CASH_TRANSACTION_MASTER_ProjectID]
  ON [dbo].[CASH_TRANSACTION_MASTER] ([ProjectID])
  ON [PRIMARY]
GO