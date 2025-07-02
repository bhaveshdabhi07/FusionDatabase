CREATE TABLE [dbo].[FleetDetails] (
  [fleetID] [int] IDENTITY,
  [RentalPrice] [money] NULL,
  [trackerCost] [money] NULL,
  [ServiceInterval] [int] NULL,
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
  [SegmentID] [int] NULL,
  [CategoryID] [int] NULL,
  [GroupID] [int] NULL,
  [ObjectTypeID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [Contract] [varchar](200) NULL,
  [ManufactureDate] [datetime] NULL,
  [TagAxle] [bit] NULL,
  [CarrierType] [varchar](500) NULL,
  [TyreSize] [varchar](500) NULL,
  [ManufacturerID] [int] NULL,
  [BodyTypeID] [int] NULL,
  [CostCentreID] [int] NULL,
  [Length] [decimal](18, 2) NULL,
  [Width] [decimal](18, 2) NULL,
  [Height] [decimal](18, 2) NULL,
  [Volume] [decimal](18, 2) NULL,
  [GVM] [decimal] NULL,
  [Tare] [decimal] NULL,
  [Payload] [decimal] NULL,
  [BrakesServInterval] [int] NULL,
  [ShortRangeFuelTankID] [int] NULL,
  [LongRangeFuelTankID] [int] NULL,
  [NrOfCameras] [int] NULL,
  [ETag] [decimal] NULL,
  [LeaseAccNo] [varchar](500) NULL,
  [LicenceType] [varchar](500) NULL,
  [LicenceTypeID] [int] NULL,
  [ChassisNo] [varchar](500) NULL,
  [Eurospec] [int] NULL,
  [FuelSaver] [bit] NULL,
  [StatusID] [int] NULL,
  [FullDescription] [nvarchar](max) NULL,
  [TrackingID] [nvarchar](max) NULL,
  [FridgeTypeID] [int] NULL,
  [FridgeMakeID] [int] NULL,
  [FridgeSizeID] [int] NULL,
  [ObjectID] [nvarchar](max) NULL,
  [TowTypeID] [int] NULL,
  [FridgeServiceInterval] [int] NULL,
  [TrackingDeviceID2] [int] NULL,
  [BankFinAccNo] [varchar](5000) NULL,
  [TrailerType] [varchar](5000) NULL,
  [BodyMake] [varchar](max) NULL,
  [Year] [int] NULL,
  [WarrantyStatusID] [int] NULL,
  [ServicePartnerID] [int] NULL,
  [Ton] [decimal](18, 2) NULL,
  [TransUnionCode] [nvarchar](500) NULL,
  [ValuationDate] [datetime] NULL,
  [TradeValue] [decimal](18, 2) NULL,
  [RetailValue] [decimal](18, 2) NULL,
  [BodyValue] [decimal](18, 2) NULL,
  [ExtrasValue] [decimal](18, 2) NULL,
  [TotalInsuredValue] [decimal](18, 2) NULL,
  [InsuranceStatusID] [int] NULL,
  [SariaID] [int] NULL,
  [InsuredWithID] [int] NULL,
  [InsurancePerc] [decimal](18, 2) NULL,
  [InsurancePayment] [decimal](18, 2) NULL,
  [PricePaid] [decimal](18, 2) NULL,
  [DepositPaid] [decimal](18, 2) NULL,
  [MonthlyInstallments] [decimal](18, 2) NULL,
  [FinanceStartDate] [datetime] NULL,
  [SettlementDate] [datetime] NULL,
  [MonthsToRun] [decimal](18, 2) NULL,
  [StillOwe] [decimal](18, 2) NULL,
  [MonthsInStock] [decimal](18, 2) NULL,
  [BoughtFrom] [nvarchar](500) NULL,
  [ResellValueInclVAT] [decimal](18, 2) NULL,
  [VehicleOwnerGroupID] [int] NULL,
  [AtClientID] [int] NULL,
  [Tag] [decimal](18, 2) NULL,
  [TrailerRegsV] [decimal](18, 2) NULL,
  [TowbarTailLiftEtc] [varchar](500) NULL,
  [AvgValExVat] [decimal](18, 2) NULL,
  [SoldInfo] [decimal](18, 2) NULL,
  [Total1] [decimal](18, 2) NULL,
  [Total2] [decimal](18, 2) NULL,
  [CreatedBy] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [DriverID] [int] NULL,
  [FleetAdminID] [int] NULL,
  [CarrierTypeID] [int] NULL,
  [DispatchPalletQTY] [int] NULL,
  [ExpectedPalletQTY] [int] NULL,
  [ReturnePalletQTY] [int] NULL,
  [PalletPrice] [money] NULL,
  [PalletQTYChargeable] [money] NULL,
  [PalletTypeID] [bigint] NULL,
  [ReasonID] [bigint] NULL,
  [SalesRegionID] [int] NULL,
  CONSTRAINT [PK_FleetDetails] PRIMARY KEY CLUSTERED ([fleetID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD FOREIGN KEY ([CarrierTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_AccASSET] FOREIGN KEY ([AssetID]) REFERENCES [dbo].[AccASSET] ([AssetID])
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_Lookup] FOREIGN KEY ([LicenceTypeID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_Lookup_SalesRegion] FOREIGN KEY ([SalesRegionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_Staff] FOREIGN KEY ([DriverID]) REFERENCES [dbo].[Staff] ([StaffID])
GO

ALTER TABLE [dbo].[FleetDetails]
  ADD CONSTRAINT [FK_FleetDetails_Staff1] FOREIGN KEY ([FleetAdminID]) REFERENCES [dbo].[Staff] ([StaffID])
GO