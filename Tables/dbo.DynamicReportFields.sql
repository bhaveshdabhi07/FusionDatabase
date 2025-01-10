CREATE TABLE [dbo].[DynamicReportFields] (
  [ReportFieldID] [bigint] IDENTITY,
  [FieldNumber] [int] NULL,
  [Label] [varchar](255) NULL,
  [ColumnWidth] [int] NULL,
  [ReportID] [int] NULL,
  CONSTRAINT [PK_DynamicReportFields] PRIMARY KEY CLUSTERED ([ReportFieldID])
)
ON [PRIMARY]
GO