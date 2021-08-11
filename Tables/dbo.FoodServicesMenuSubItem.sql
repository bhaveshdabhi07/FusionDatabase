CREATE TABLE [dbo].[FoodServicesMenuSubItem] (
  [SubMenuItemID] [int] IDENTITY,
  [MainStockID] [int] NULL,
  [MenuID] [int] NULL,
  [MenuTypeID] [int] NULL,
  [MenuItemID] [int] NULL,
  [SubStockID] [int] NULL,
  [SubItemQTY] [decimal](18, 2) NULL,
  [WastagePerc] [int] NULL,
  [Strenght] [int] NULL,
  [Wastage] [int] NULL,
  [PriceCategoryID] [int] NULL,
  [SoldBy] [int] NULL,
  CONSTRAINT [PK_FoodServicesMenuSubItem] PRIMARY KEY CLUSTERED ([SubMenuItemID])
)
ON [PRIMARY]
GO