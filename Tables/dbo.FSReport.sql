CREATE TABLE [dbo].[FSReport] (
  [FSReportID] [int] IDENTITY,
  [Datecreated] [datetime] NULL CONSTRAINT [DF_FSReport_Datecreated] DEFAULT (getdate()),
  [weekdays] [varchar](50) NULL,
  [IsSent] [int] NULL,
  [FilePath] [varchar](1000) NULL,
  [TimeSent] [datetime] NULL,
  [ReportName] [varchar](50) NULL,
  [WeekDate] [varchar](50) NULL
)
ON [PRIMARY]
GO