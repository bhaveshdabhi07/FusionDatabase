CREATE TABLE [dbo].[TripPassengers] (
  [PassengerID] [int] IDENTITY,
  [BookingID] [int] NULL,
  [CellNr] [varchar](1000) NULL,
  [Surname] [varchar](1000) NULL,
  [Initials] [varchar](500) NULL,
  [Title] [int] NULL,
  [FareClass] [int] NULL,
  [PassType] [int] NULL,
  [IDNumber] [varchar](500) NULL,
  [Infant] [bit] NULL,
  [Nationality] [int] NULL,
  [SeatID] [varchar](500) NULL,
  [SeatNo] [varchar](500) NULL,
  [FirstName] [varchar](1000) NULL,
  [IsBoarded] [bit] NULL,
  CONSTRAINT [PK_TripPassengers] PRIMARY KEY CLUSTERED ([PassengerID])
)
ON [PRIMARY]
GO