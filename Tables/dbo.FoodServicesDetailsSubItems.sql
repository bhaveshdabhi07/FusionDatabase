CREATE TABLE [dbo].[FoodServicesDetailsSubItems] (
  [SubItemID] [int] IDENTITY,
  [MainItemID] [int] NULL,
  [StockID] [int] NULL,
  [QTY] [decimal](18, 2) NULL,
  [StockCode] [varchar](100) NULL,
  [StockDescription] [varchar](500) NULL,
  [FoodServicesID] [int] NULL,
  [WastagePerc] [int] NULL,
  [Strenght] [int] NULL,
  [Wastage] [int] NULL,
  [PriceCategoryID] [int] NULL,
  [NewQTY] [int] NULL,
  [SoldBy] [int] NULL,
  CONSTRAINT [PK_FoodServicesDetailsSubItems] PRIMARY KEY CLUSTERED ([SubItemID])
)
ON [PRIMARY]
GO