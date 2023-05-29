CREATE TABLE [dbo].[ReportDataSourceParameters] (
  [ID] [int] IDENTITY,
  [Precision] [int] NOT NULL,
  [ReportDataSourceID] [int] NOT NULL,
  [Caption] [varchar](500) NULL,
  [Name] [varchar](500) NULL,
  [Type] [varchar](50) NULL,
  [LookupQuery] [varchar](5000) NULL,
  [DisplayField] [varchar](500) NULL,
  [ValueField] [varchar](500) NULL,
  [DataType] [varchar](50) NULL,
  [Size] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO