CREATE TABLE [dbo].[Hume_ExpiredDamaged] (
  [ExpiredDamageID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [Lot] [varchar](500) NULL,
  [Warehouse] [int] NULL,
  [WarehouseFrom] [int] NULL,
  [Supplier] [int] NULL,
  [DateCreated] [datetime] NULL,
  [Available] [varchar](50) NULL,
  [OnHand] [varchar](50) NULL,
  [ActualCost] [varchar](50) NULL,
  [QuantityReserved] [varchar](50) NULL,
  [ExpiryDate] [datetime] NULL,
  [ShipQuantity] [varchar](50) NULL,
  [Comment] [nvarchar](max) NULL,
  [StockImage] [nvarchar](max) NULL,
  [ReportType] [int] NULL,
  [OnOffer] [varchar](50) NULL,
  [PalPrice] [varchar](50) NULL,
  [BoxPrice] [varchar](50) NULL,
  CONSTRAINT [PK_Hume_ExpiredDamaged] PRIMARY KEY CLUSTERED ([ExpiredDamageID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO