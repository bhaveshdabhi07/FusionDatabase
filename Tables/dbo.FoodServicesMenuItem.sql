CREATE TABLE [dbo].[FoodServicesMenuItem] (
  [MenuItemID] [int] IDENTITY,
  [MenuID] [int] NULL,
  [MenuTypeID] [int] NULL,
  [StockID] [int] NULL,
  [QTY] [float] NULL,
  CONSTRAINT [PK_FoodServicesMenuItem] PRIMARY KEY CLUSTERED ([MenuItemID])
)
ON [PRIMARY]
GO