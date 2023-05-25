CREATE TABLE [dbo].[LoadPlanTrips] (
  [TripID] [int] IDENTITY,
  [PlanID] [int] NULL,
  [BayNo] [int] NULL,
  [RouteID] [int] NULL,
  [LoadingDate] [datetime] NULL,
  [StatusID] [int] NULL,
  [VehicleID] [int] NULL,
  [TripName] [varchar](500) COLLATE Latin1_General_BIN NULL,
  [TypeID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  CONSTRAINT [PK_LoadPlanTrips] PRIMARY KEY CLUSTERED ([TripID])
)
ON [PRIMARY]
GO