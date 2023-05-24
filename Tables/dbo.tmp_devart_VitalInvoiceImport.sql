CREATE TABLE [dbo].[tmp_devart_VitalInvoiceImport] (
  [ID] [int] IDENTITY,
  [AccountNum] [nvarchar](4000) NULL,
  [ReportCat] [nvarchar](4000) NULL,
  [Code] [nvarchar](4000) NULL,
  [Description] [nvarchar](4000) NULL,
  [Comments] [nvarchar](4000) NULL,
  [Divisions] [nvarchar](4000) NULL,
  [PayRun] [nvarchar](4000) NULL,
  [Qty] [nvarchar](4000) NULL,
  [Price] [nvarchar](4000) NULL,
  [PONum] [nvarchar](4000) NULL,
  [Date] [datetime] NULL
)
ON [PRIMARY]
GO