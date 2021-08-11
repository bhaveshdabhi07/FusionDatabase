CREATE TABLE [dbo].[EntityResources] (
  [EntityResID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [StockID] [int] NULL,
  [quoted] [int] NULL,
  [accepted] [int] NULL
)
ON [PRIMARY]
GO