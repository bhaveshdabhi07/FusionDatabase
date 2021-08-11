CREATE TABLE [dbo].[AccEntityStockTypeRestricted] (
  [EntityStockTypeRestrictedID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [StockTypeID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_AccEntityStockTypeRestricted] PRIMARY KEY CLUSTERED ([EntityStockTypeRestrictedID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccEntityStockTypeRestricted]
  ADD CONSTRAINT [FK_AccEntityStockTypeRestricted_CreatedBy] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[Users] ([UserID])
GO

ALTER TABLE [dbo].[AccEntityStockTypeRestricted]
  ADD CONSTRAINT [FK_AccEntityStockTypeRestricted_EntityID] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[AccEntityStockTypeRestricted]
  ADD CONSTRAINT [FK_AccEntityStockTypeRestricted_StockTypeID] FOREIGN KEY ([StockTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO