CREATE TABLE [dbo].[Report_SchedulerSet] (
  [ReportScheduleSetID] [bigint] IDENTITY,
  [WeekDay] [varchar](50) NULL,
  [TimeToSend] [varchar](50) NULL,
  [MonthlyDate] [int] NULL,
  [EntityID] [bigint] NULL,
  [ReportID] [int] NULL,
  CONSTRAINT [PK_Report_SchedulerSet] PRIMARY KEY CLUSTERED ([ReportScheduleSetID])
)
ON [PRIMARY]
GO