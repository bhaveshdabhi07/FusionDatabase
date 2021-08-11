CREATE TABLE [dbo].[TicketReport] (
  [TicketReportMailID] [int] IDENTITY,
  [DateCreated] [datetime] NULL,
  [IsSent] [bit] NULL,
  [WeekDays] [varchar](50) NULL,
  [WeekDate] [varchar](50) NULL,
  [DateSent] [datetime] NULL,
  [Report] [varchar](50) NULL,
  [Email] [varchar](100) NULL,
  [ReportName] [varchar](100) NULL,
  [IsDailyJob] [bit] NULL
)
ON [PRIMARY]
GO