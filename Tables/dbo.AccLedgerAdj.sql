CREATE TABLE [dbo].[AccLedgerAdj] (
  [AccLedgerAdjID] [int] IDENTITY NOT FOR REPLICATION,
  [AdjDate] [datetime] NULL,
  [Notes] [varchar](200) NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [TotalEx] [money] NULL,
  [DivisionID] [int] NULL,
  [Type] [varchar](50) NULL,
  [isDebit] [bit] NULL,
  [GL] [varchar](100) NULL
)
ON [PRIMARY]
GO