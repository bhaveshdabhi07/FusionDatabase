CREATE TABLE [dbo].[Report_Scheduler] (
  [ReportScheduleID] [bigint] IDENTITY,
  [ReportName] [varchar](100) NULL,
  [ReportPath] [varchar](500) NULL,
  [ReportParamaeter] [nvarchar](500) NULL,
  [ReportPeriod] [varchar](50) NULL,
  [WeekDay] [varchar](50) NULL,
  [TimeToSend] [varchar](50) NULL,
  [MonthlyDate] [int] NULL,
  [FileName] [varchar](100) NULL,
  [IsInActive] [bit] NULL,
  [ReportCategory] [varchar](50) NULL,
  CONSTRAINT [PK_Report_Scheduler] PRIMARY KEY CLUSTERED ([ReportScheduleID])
)
ON [PRIMARY]
GO