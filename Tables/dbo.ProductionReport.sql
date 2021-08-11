CREATE TABLE [dbo].[ProductionReport] (
  [JobID] [int] NULL,
  [CompanyName] [varchar](500) NULL,
  [JobName] [varchar](500) NULL,
  [JobDescription] [varchar](500) NULL,
  [CreatedDate] [varchar](500) NULL,
  [Date] [datetime] NULL,
  [Value] [float] NULL,
  [CustomerDueDate] [datetime] NULL,
  [Status] [varchar](500) NULL
)
ON [PRIMARY]
GO