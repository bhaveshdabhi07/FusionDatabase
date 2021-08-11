CREATE TABLE [dbo].[AccQuickSale] (
  [QuickSaleLineID] [int] IDENTITY,
  [StockID] [int] NULL,
  [QTY] [int] NULL,
  [CostPrice] [float] NULL,
  [SellingPrice] [float] NULL,
  [UserID] [int] NULL,
  [PriceCategoryID] [int] NULL,
  [ContainerID] [int] NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_AccQuickSale] PRIMARY KEY CLUSTERED ([QuickSaleLineID])
)
ON [PRIMARY]
GO