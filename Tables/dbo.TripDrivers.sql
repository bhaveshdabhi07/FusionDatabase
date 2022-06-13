CREATE TABLE [dbo].[TripDrivers] (
  [TripDriverID] [int] IDENTITY,
  [TripID] [int] NULL,
  [DriverID] [int] NULL,
  CONSTRAINT [PK_TripDrivers] PRIMARY KEY CLUSTERED ([TripDriverID])
)
ON [PRIMARY]
GO