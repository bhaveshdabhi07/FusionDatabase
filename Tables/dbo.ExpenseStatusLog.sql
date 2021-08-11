CREATE TABLE [dbo].[ExpenseStatusLog] (
  [ID] [int] IDENTITY,
  [Status] [varchar](100) NULL,
  [OldStatus] [varchar](100) NULL,
  [Date] [datetime] NULL,
  [userid] [int] NULL,
  [OnlineApprover] [int] NULL,
  [DocID] [bigint] NULL,
  [IPAddress] [varchar](50) NULL,
  CONSTRAINT [PK_ExpenseStatusLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO