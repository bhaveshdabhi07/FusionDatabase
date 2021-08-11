CREATE TABLE [dbo].[TripDetails] (
  [TripID] [int] IDENTITY,
  [NoOfSeats] [int] NULL,
  [BusID] [int] NULL,
  [Board] [int] NULL,
  [Destination] [int] NULL,
  [Recurrence] [varchar](500) NULL,
  [EstimatedDepartureTime] [time] NULL,
  [EstimatedDurationOfTrip] [varchar](500) NULL,
  [SeatAllocation] [int] NULL,
  [Notes] [nvarchar](max) NULL,
  [CostPerSeat] [decimal](18, 2) NULL,
  [DateAdded] [datetime] NULL,
  [AddedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [Day] [varchar](500) NULL,
  [TripName] [varchar](5000) NULL,
  [StatusID] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  CONSTRAINT [PK_TripDetails] PRIMARY KEY CLUSTERED ([TripID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO