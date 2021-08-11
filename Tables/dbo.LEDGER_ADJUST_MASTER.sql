CREATE TABLE [dbo].[LEDGER_ADJUST_MASTER] (
  [DocID] [bigint] IDENTITY NOT FOR REPLICATION,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [LastEditedBy] [int] NULL,
  [LastEditedDate] [datetime] NULL,
  [IsComplete] [bit] NULL,
  [TransNotes] [varchar](1000) NULL,
  [IsInterAccountTransfer] [bit] NULL,
  [IsInterLedgerTransfer] [bit] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [Currency] [varchar](50) NULL,
  [ROE] [float] NULL,
  [IsYearEnd] [bit] NULL,
  [Archived] [bit] NULL,
  CONSTRAINT [PK_LEDGER_ADJUST_MASTER] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_LEDGER_ADJUST_MASTER_Archived]
  ON [dbo].[LEDGER_ADJUST_MASTER] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LEDGER_ADJUST_MASTER_IsInterLedgerTransfer]
  ON [dbo].[LEDGER_ADJUST_MASTER] ([IsInterLedgerTransfer])
  ON [PRIMARY]
GO