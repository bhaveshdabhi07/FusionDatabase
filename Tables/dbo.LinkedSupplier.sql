CREATE TABLE [dbo].[LinkedSupplier] (
  [LinkedSupplierID] [int] IDENTITY,
  [SupplierLinked] [int] NOT NULL,
  [SupplierID] [int] NOT NULL,
  CONSTRAINT [PK_LinkedSupplier] PRIMARY KEY CLUSTERED ([LinkedSupplierID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[LinkedSupplier]
  ADD CONSTRAINT [FK_LINKEDSUPPLIER_SupplierID] FOREIGN KEY ([SupplierID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[LinkedSupplier]
  ADD CONSTRAINT [FK_LINKEDSUPPLIER_SupplierLinked] FOREIGN KEY ([SupplierLinked]) REFERENCES [dbo].[Entity] ([EntityID])
GO