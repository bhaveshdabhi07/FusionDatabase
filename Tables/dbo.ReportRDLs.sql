CREATE TABLE [dbo].[ReportRDLs] (
  [ID] [int] IDENTITY,
  [Name] [varchar](500) NOT NULL,
  [ReportPath] [varchar](500) NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO