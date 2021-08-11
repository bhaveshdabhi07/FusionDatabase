CREATE TABLE [dbo].[AccommodationInventory] (
  [RoomInventoryID] [int] IDENTITY,
  [AccommodationID] [int] NULL,
  [RoomID] [int] NULL,
  [Stockcode] [varchar](50) NULL,
  [StockDesc] [varchar](500) NULL,
  [QTY] [int] NULL,
  CONSTRAINT [PK_AccommodationInventory] PRIMARY KEY CLUSTERED ([RoomInventoryID])
)
ON [PRIMARY]
GO