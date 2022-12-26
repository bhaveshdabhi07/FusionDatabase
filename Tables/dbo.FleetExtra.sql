CREATE TABLE [dbo].[FleetExtra] (
  [FleetExtraID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [ExtraID] [int] NOT NULL,
  CONSTRAINT [PK_FleetExtra] PRIMARY KEY CLUSTERED ([FleetExtraID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetExtra]
  ADD CONSTRAINT [FK_FleetExtra_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO