CREATE TABLE [dbo].[TourVehicles] (
  [TourVehicleID] [int] IDENTITY,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [FleetID] [int] NULL,
  [isHired] [bit] NULL,
  [TourID] [int] NULL,
  [StartOdo] [varchar](50) NULL,
  [EndOdo] [varchar](50) NULL
)
ON [PRIMARY]
GO