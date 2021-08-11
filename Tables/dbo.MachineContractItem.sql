CREATE TABLE [dbo].[MachineContractItem] (
  [MachineContractItemID] [bigint] IDENTITY,
  [MachineConfigID] [int] NULL,
  [StockID] [bigint] NULL,
  [ExpectedUsage] [float] NULL,
  [PeriodType] [int] NULL,
  CONSTRAINT [PK_MachineContractItem] PRIMARY KEY CLUSTERED ([MachineContractItemID])
)
ON [PRIMARY]
GO