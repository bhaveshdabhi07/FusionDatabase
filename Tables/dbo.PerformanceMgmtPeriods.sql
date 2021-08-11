CREATE TABLE [dbo].[PerformanceMgmtPeriods] (
  [Id] [int] IDENTITY,
  [UserId] [int] NOT NULL,
  [ContractFrom] [int] NOT NULL,
  [ContractTo] [int] NOT NULL,
  [InterimFrom] [int] NOT NULL,
  [InterimTo] [int] NOT NULL,
  [FinalFrom] [int] NOT NULL,
  [FinalTo] [int] NOT NULL,
  [CreateDate] [datetime] NULL
)
ON [PRIMARY]
GO