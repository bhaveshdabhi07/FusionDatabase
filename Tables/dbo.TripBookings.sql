CREATE TABLE [dbo].[TripBookings] (
  [BookingID] [int] IDENTITY,
  [TripID] [int] NULL,
  [Date] [datetime] NULL,
  [NoOfSeats] [int] NULL,
  [DateAdded] [datetime] NULL,
  [AddedBy] [int] NULL,
  [FullName] [varchar](500) NULL,
  [Tel] [varchar](50) NULL,
  [Notes] [nvarchar](max) NULL,
  [CollectionID] [int] NULL,
  [isBoarded] [bit] NULL,
  CONSTRAINT [PK_TripBookings] PRIMARY KEY CLUSTERED ([BookingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO