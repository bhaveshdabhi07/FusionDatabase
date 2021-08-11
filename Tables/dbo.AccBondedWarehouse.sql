CREATE TABLE [dbo].[AccBondedWarehouse] (
  [BondedWarehouseID] [int] IDENTITY,
  [ContainerID] [int] NULL,
  [ExcludedDutyTaxID] [bigint] NULL,
  [SupplierID] [int] NULL,
  CONSTRAINT [PK_AccBondedWarehouse] PRIMARY KEY CLUSTERED ([BondedWarehouseID])
)
ON [PRIMARY]
GO