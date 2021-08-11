CREATE TABLE [dbo].[ReportDataSources] (
  [ID] [int] IDENTITY,
  [ReportID] [int] NOT NULL,
  [DataSourceName] [varchar](50) NOT NULL,
  [Query] [varchar](5000) NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO