CREATE TABLE [dbo].[LoadPlanTrips] (
  [TripID] [int] NOT NULL,
  [PlanID] [int] NULL,
  [BayNo] [int] NULL,
  [RouteID] [int] NULL,
  [LoadingDate] [datetime] NULL,
  [StatusID] [int] NULL,
  [VehicleID] [int] NULL,
  CONSTRAINT [PK_LoadPlanTrips] PRIMARY KEY CLUSTERED ([TripID])
)
ON [PRIMARY]
GO