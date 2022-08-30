CREATE TABLE [dbo].[LIABILITY_SCHEDULE] (
  [LineID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [SchedDate] [datetime] NULL,
  [IntValue] [money] NULL,
  [CapitalValue] [money] NULL,
  [Balance] [money] NULL,
  [MonthlyValue] [money] NULL
)
ON [PRIMARY]
GO