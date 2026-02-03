CREATE TABLE [dbo].[AddMachineLink] (
  [ID] [int] IDENTITY,
  [MachineConfigID] [int] NULL,
  [AddPremisesID] [int] NULL,
  CONSTRAINT [PK_AddMachineLink] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AddMachineLink]
  ADD CONSTRAINT [FK_AddMachineLink_AddPremises] FOREIGN KEY ([AddPremisesID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[AddMachineLink]
  ADD CONSTRAINT [FK_AddMachineLink_MachineDetails] FOREIGN KEY ([MachineConfigID]) REFERENCES [dbo].[MachineDetails] ([MachineConfigID])
GO