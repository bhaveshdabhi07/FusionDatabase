CREATE TABLE [dbo].[EntitySuppliers] (
  [EntitySuppliersID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [SupplierID] [int] NULL,
  [SiteNumber] [varchar](50) NULL,
  [DivisionID] [int] NULL
)
ON [PRIMARY]
GO