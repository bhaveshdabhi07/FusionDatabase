CREATE TABLE [dbo].[UserStockFavourite] (
  [UserStockFavouriteID] [int] IDENTITY,
  [UserID] [int] NULL,
  [StockID] [bigint] NULL,
  CONSTRAINT [PK_UserStockFavourite] PRIMARY KEY CLUSTERED ([UserStockFavouriteID])
)
ON [PRIMARY]
GO