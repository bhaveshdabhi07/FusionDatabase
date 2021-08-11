CREATE TABLE [dbo].[SpecialAllocationStock] (
  [SpecialAllocationStockID] [int] IDENTITY NOT FOR REPLICATION,
  [SpecialAllocationID] [int] NULL,
  [StockID] [int] NULL
)
ON [PRIMARY]
GO