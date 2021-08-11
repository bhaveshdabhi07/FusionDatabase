CREATE TABLE [dbo].[FleetDetails] (
  [fleetID] [int] IDENTITY,
  [RentalPrice] [money] NULL,
  [trackerCost] [money] NULL,
  [Service] [money] NULL,
  [LicenseExp] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ModiifiedDate] [datetime] NULL,
  [EngineCapacity] [int] NULL,
  [VINNum] [varchar](100) NULL,
  [isHired] [bit] NULL,
  [fuelusage] [float] NULL,
  [EngineNumber] [varchar](100) NULL,
  [PermitExpiry] [datetime] NULL,
  [FuelTypeID] [int] NULL,
  [PassengerCapacity] [int] NULL,
  [TrackingDeviceID] [int] NULL,
  [TrackerIdentifier] [varchar](100) NULL,
  [OperatingPermit] [varchar](50) NULL,
  [DivisionID] [int] NULL,
  [InsuranceCost] [money] NULL,
  [TareWeight] [float] NULL,
  [MaxLoadWeight] [float] NULL,
  [MaxLoadVolume] [float] NULL,
  [AssetID] [int] NULL,
  [LoadRatingID] [int] NULL,
  [RegNum] [varchar](100) NULL,
  [VehicleTypeID] [int] NULL,
  [VehicleMakeID] [int] NULL,
  [VehicleModel] [varchar](500) NULL,
  [VehicleYear] [datetime] NULL,
  CONSTRAINT [PK_FleetDetails] PRIMARY KEY CLUSTERED ([fleetID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_AccASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO