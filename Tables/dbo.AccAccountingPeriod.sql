CREATE TABLE [dbo].[AccAccountingPeriod] (
  [AccPeriodID] [int] IDENTITY NOT FOR REPLICATION,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [IsClosed] [bit] NULL,
  [PNumber] [int] NULL,
  [IsArchived] [bit] NULL,
  [DivisionID] [int] NULL,
  PRIMARY KEY CLUSTERED ([AccPeriodID])
)
ON [PRIMARY]
GO