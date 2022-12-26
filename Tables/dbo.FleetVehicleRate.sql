CREATE TABLE [dbo].[FleetVehicleRate] (
  [FleetVehicleRateID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [ContractStartDate] [datetime] NULL,
  [ContractEndDate] [datetime] NULL,
  [RateExclVAT] [decimal](18, 2) NULL,
  [ContractTypeID] [int] NULL,
  CONSTRAINT [PK_FleetVehicleRate] PRIMARY KEY CLUSTERED ([FleetVehicleRateID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetVehicleRate]
  ADD CONSTRAINT [FK_FleetVehicleRate_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO