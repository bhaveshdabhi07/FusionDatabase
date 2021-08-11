CREATE TABLE [dbo].[entityDiscount] (
  [disID] [int] IDENTITY NOT FOR REPLICATION,
  [StockTypeID] [int] NULL,
  [discount] [varchar](50) NULL,
  [EntityID] [int] NULL,
  CONSTRAINT [PK_entityDiscount] PRIMARY KEY CLUSTERED ([disID])
)
ON [PRIMARY]
GO