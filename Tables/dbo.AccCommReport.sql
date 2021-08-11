CREATE TABLE [dbo].[AccCommReport] (
  [CommReportID] [int] IDENTITY,
  [RptRunDate] [datetime] NULL,
  [RptExpDate] [datetime] NULL,
  [DocsFrom] [datetime] NULL,
  [DocsTo] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([CommReportID])
)
ON [PRIMARY]
GO