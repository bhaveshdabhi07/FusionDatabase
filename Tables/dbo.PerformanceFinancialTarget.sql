CREATE TABLE [dbo].[PerformanceFinancialTarget] (
  [FinancialTargetID] [int] IDENTITY,
  [OccLevelID] [int] NULL,
  [OccCategoryID] [int] NULL,
  [CompanyExecutive] [varchar](500) NULL,
  [Threshold] [float] NULL,
  [Target] [float] NULL,
  [Stretch] [float] NULL,
  [Actual] [float] NULL,
  [TargetVal] [float] NULL,
  [Score] [float] NULL,
  [ReportCategoryID] [int] NULL,
  CONSTRAINT [PK_PerformanceFinancialTarget] PRIMARY KEY CLUSTERED ([FinancialTargetID])
)
ON [PRIMARY]
GO