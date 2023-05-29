CREATE TABLE [dbo].[ReportDataSources] (
  [ID] [int] IDENTITY,
  [ReportID] [int] NOT NULL,
  [DataSourceName] [varchar](50) NULL,
  [Query] [varchar](5000) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO