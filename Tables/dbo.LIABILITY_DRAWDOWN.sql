CREATE TABLE [dbo].[LIABILITY_DRAWDOWN] (
  [LineID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [AddedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DrawdownValue] [float] NULL,
  CONSTRAINT [PK_LIABILITY_DRAWDOWN] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO