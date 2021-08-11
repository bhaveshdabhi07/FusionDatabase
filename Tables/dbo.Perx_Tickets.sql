CREATE TABLE [dbo].[Perx_Tickets] (
  [PerxTicketID] [bigint] IDENTITY,
  [Store] [varchar](500) NULL,
  [TransactionDate] [varchar](100) NULL,
  [WaitingTime] [varchar](500) NULL,
  [ServeTime] [varchar](500) NULL,
  CONSTRAINT [PK_Perx_Tickets] PRIMARY KEY CLUSTERED ([PerxTicketID])
)
ON [PRIMARY]
GO