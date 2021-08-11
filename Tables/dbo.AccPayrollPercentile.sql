CREATE TABLE [dbo].[AccPayrollPercentile] (
  [PercentileID] [int] IDENTITY,
  [Percentile50] [varchar](100) NULL,
  [Year] [int] NULL,
  [BusinessUnit] [varchar](1000) NULL,
  [ImportDate] [datetime] NULL,
  [ReportCategory] [varchar](1000) NULL,
  [Division] [varchar](1000) NULL,
  [OccLevel] [varchar](1000) NULL,
  CONSTRAINT [PK_AccPayrollPercentile] PRIMARY KEY CLUSTERED ([PercentileID])
)
ON [PRIMARY]
GO