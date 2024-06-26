CREATE TABLE [dbo].[MachineLink] (
  [ID] [int] IDENTITY,
  [MachineConfigID] [int] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([EntityContactID]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([MachineConfigID]) REFERENCES [dbo].[MachineDetails] ([MachineConfigID])
GO