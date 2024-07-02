CREATE TABLE [dbo].[MachineLink] (
  [ID] [int] IDENTITY,
  [MachineConfigID] [int] NOT NULL,
  [Entity_EntityID] [int] NULL,
  [EntityContact_EntityContactID] [int] NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([Entity_EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([EntityContact_EntityContactID]) REFERENCES [dbo].[EntityContact] ([EntityContactID])
GO

ALTER TABLE [dbo].[MachineLink]
  ADD FOREIGN KEY ([MachineConfigID]) REFERENCES [dbo].[MachineDetails] ([MachineConfigID])
GO