CREATE TABLE [dbo].[Hume_QuoteReportMapping] (
  [HumeReportMappingID] [int] IDENTITY,
  [ReportType] [int] NULL,
  [ReportLineID] [int] NULL,
  [QuoteLineID] [bigint] NULL,
  CONSTRAINT [PK_Hume_QuoteReportMapping] PRIMARY KEY CLUSTERED ([HumeReportMappingID])
)
ON [PRIMARY]
GO