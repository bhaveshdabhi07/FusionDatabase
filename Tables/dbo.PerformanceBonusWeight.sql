CREATE TABLE [dbo].[PerformanceBonusWeight] (
  [PerformanceWeightID] [int] IDENTITY,
  [KPAKPIID] [int] NULL,
  [Weight] [float] NULL,
  [Type] [int] NULL,
  [Role] [int] NULL,
  [Category] [int] NULL,
  [ReportCategory] [int] NULL,
  CONSTRAINT [PK_PerformanceBonusWeight] PRIMARY KEY CLUSTERED ([PerformanceWeightID])
)
ON [PRIMARY]
GO