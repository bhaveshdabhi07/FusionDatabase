CREATE TABLE [dbo].[EntitySuppliers] (
  [EntitySuppliersID] [bigint] IDENTITY,
  [EntityID] [int] NULL,
  [SupplierID] [int] NULL,
  [SiteNumber] [varchar](50) NULL,
  [DivisionID] [int] NULL,
  CONSTRAINT [PK_EntitySuppliers] PRIMARY KEY CLUSTERED ([EntitySuppliersID])
)
ON [PRIMARY]
GO