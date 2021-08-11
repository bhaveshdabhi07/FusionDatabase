CREATE TABLE [dbo].[TempStockControlExport] (
  [StockID] [int] NULL,
  [Type] [varchar](500) NULL,
  [Sub Type] [varchar](500) NULL,
  [Code] [varchar](500) NULL,
  [Description] [varchar](8000) NULL,
  [Unit] [varchar](500) NULL,
  [Bulk Cost Price Ex. VAT] [varchar](500) NULL,
  [Total Weight (KG)] [varchar](500) NULL,
  [Total In Stores] [varchar](500) NULL,
  [On Sales Order] [varchar](500) NULL,
  [Required For Manufacture] [varchar](500) NULL,
  [Available] [varchar](500) NULL,
  [On Purchase Order] [varchar](500) NULL,
  [Under Manufacture] [varchar](500) NULL,
  [Lead Time (Hrs)] [varchar](500) NULL,
  [Next Arrival] [varchar](500) NULL,
  [Re-Order Level] [varchar](500) NULL,
  [Fulfillment Level] [varchar](500) NULL,
  [Recommended Qty For Purchase] [varchar](500) NULL
)
ON [PRIMARY]
GO