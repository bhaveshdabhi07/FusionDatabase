CREATE TABLE [dbo].[GenericReportSchemaTable] (
  [SchemaID] [int] IDENTITY,
  [ReportType] [varchar](100) NULL,
  [ColumnNum] [int] NULL,
  [ColumnName] [varchar](100) NULL,
  [ColumnDataType] [varchar](100) NULL,
  CONSTRAINT [PK__GenericR__95006FDA54872547] PRIMARY KEY CLUSTERED ([SchemaID])
)
ON [PRIMARY]
GO