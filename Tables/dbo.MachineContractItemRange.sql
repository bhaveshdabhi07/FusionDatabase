CREATE TABLE [dbo].[MachineContractItemRange] (
  [MachineContractItemRangeID] [bigint] IDENTITY,
  [MachineContractItemID] [bigint] NULL,
  [QtyFrom] [float] NULL,
  [QtyTo] [float] NULL,
  [PriceEx] [float] NULL,
  CONSTRAINT [PK_MachineContractItemRange] PRIMARY KEY CLUSTERED ([MachineContractItemRangeID])
)
ON [PRIMARY]
GO