CREATE TABLE [dbo].[LeaveReportSent] (
  [SentID] [int] IDENTITY,
  [Names] [varchar](100) NULL,
  [Logtime] [datetime] NULL,
  [ReportType] [varchar](50) NULL,
  [FieldName] [nvarchar](500) NULL
)
ON [PRIMARY]
GO