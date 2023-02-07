CREATE TABLE [dbo].[FleetServiceDetails] (
  [FleetServiceID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [FleetServiceTypeID] [int] NULL,
  [ServiceDate] [datetime] NOT NULL,
  [ServiceAt] [int] NOT NULL,
  [ODODescriptionID] [int] NULL,
  CONSTRAINT [PK_FleetService] PRIMARY KEY CLUSTERED ([FleetServiceID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetServiceDetails]
  ADD CONSTRAINT [FK_FleetService_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO

ALTER TABLE [dbo].[FleetServiceDetails]
  ADD CONSTRAINT [FK_FleetServiceDetails_ODODescription] FOREIGN KEY ([ODODescriptionID]) REFERENCES [dbo].[ODODescription] ([ODODescriptionID])
GO