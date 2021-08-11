CREATE TABLE [dbo].[Warehouse_Master] (
  [WarehouseID] [int] IDENTITY,
  [Warehouse] [varchar](50) NULL,
  [Location] [varchar](50) NULL,
  [Address] [nvarchar](200) NULL,
  [Manager] [varchar](50) NULL,
  [ContactNum] [varchar](100) NULL,
  CONSTRAINT [PK_warehouses] PRIMARY KEY CLUSTERED ([WarehouseID])
)
ON [PRIMARY]
GO