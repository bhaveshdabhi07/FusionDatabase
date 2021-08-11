CREATE TABLE [dbo].[MobileApp_JobLogs_OLD] (
  [JobLogID] [int] IDENTITY,
  [LoggedUserID] [int] NULL,
  [JobsData] [varchar](8000) NULL,
  [TimeStamp] [datetime] NOT NULL,
  [JobEndDate] [datetime] NULL
)
ON [PRIMARY]
GO