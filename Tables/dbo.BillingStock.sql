CREATE TABLE [dbo].[BillingStock] (
  [stockBillID] [int] IDENTITY,
  [StockID] [int] NULL,
  [BillingdetailsID] [char](10) NULL,
  [cost] [money] NULL,
  [Stock] [varchar](50) NULL,
  [qty] [int] NULL,
  PRIMARY KEY CLUSTERED ([stockBillID])
)
ON [PRIMARY]
GO