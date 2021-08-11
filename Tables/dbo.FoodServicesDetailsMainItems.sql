CREATE TABLE [dbo].[FoodServicesDetailsMainItems] (
  [MainItemID] [int] IDENTITY,
  [MenuID] [int] NULL,
  [StockID] [int] NULL,
  [QTY] [decimal](18, 2) NULL,
  [StockCode] [varchar](100) NULL,
  [StockDescription] [varchar](500) NULL,
  [FoodServicesID] [int] NULL,
  [MenuType] [varchar](50) NULL,
  CONSTRAINT [PK_FoodServicesDetailsMainItems] PRIMARY KEY CLUSTERED ([MainItemID])
)
ON [PRIMARY]
GO