CREATE TABLE [dbo].[FleetFuelHistory] (
  [FleetFuelHistoryID] [int] IDENTITY,
  [FleetID] [int] NULL,
  [TripID] [int] NULL,
  [EntityID] [int] NULL,
  [LitresPurchased] [decimal](18, 2) NULL,
  [CostPerLiter] [decimal](18, 2) NULL
)
ON [PRIMARY]
GO