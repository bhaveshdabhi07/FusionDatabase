CREATE TABLE [dbo].[VitalInvoiceImport] (
  [ID] [int] IDENTITY,
  [AccountNum] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [ReportCat] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [PONum] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Date] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Code] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Description] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Comments] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Divisions] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [PayRun] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Qty] [nvarchar](4000) COLLATE Latin1_General_BIN NULL,
  [Price] [nvarchar](4000) COLLATE Latin1_General_BIN NULL
)
ON [PRIMARY]
GO