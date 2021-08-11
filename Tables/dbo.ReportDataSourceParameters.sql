CREATE TABLE [dbo].[ReportDataSourceParameters] (
  [ID] [int] IDENTITY,
  [Precision] [int] NOT NULL,
  [ReportDataSourceID] [int] NOT NULL,
  [Caption] [varchar](500) NOT NULL,
  [Name] [varchar](500) NOT NULL,
  [Type] [varchar](50) NOT NULL,
  [LookupQuery] [varchar](5000) NOT NULL,
  [DisplayField] [varchar](500) NOT NULL,
  [ValueField] [varchar](500) NOT NULL,
  [DataType] [varchar](50) NOT NULL,
  [Size] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO