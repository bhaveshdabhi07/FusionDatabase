CREATE TABLE [dbo].[ClientConstraints] (
  [ClientConstraintsID] [int] IDENTITY,
  [MonthlyMessageQuota] [bit] NULL,
  [MonthlyDataQuota] [bit] NULL,
  [MessagesUsed] [int] NULL,
  [DataUsed] [varchar](50) NULL,
  [LastMessageReset] [datetime] NULL,
  [LastDataReset] [datetime] NULL,
  [TimeOffset] [int] NULL,
  [WeeklyResetDay] [int] NULL,
  [IgnoreDataQuota] [bit] NULL,
  [IgnoreMessageQuota] [bit] NULL,
  [MessageQuota] [int] NULL,
  [DataQuota] [int] NULL,
  [HourlyMessageQuota] [bit] NULL,
  [HourlyDataQuota] [bit] NULL,
  [DailyMessageQuota] [bit] NULL,
  [DailyDataQuota] [bit] NULL,
  [WeeklyMessageQuota] [bit] NULL,
  [WeeklyDataQuota] [bit] NULL,
  PRIMARY KEY CLUSTERED ([ClientConstraintsID])
)
ON [PRIMARY]
GO