CREATE TABLE [dbo].[VenueRoom] (
  [VenueRoomID] [int] IDENTITY,
  [RoomName] [varchar](200) NULL,
  [VenueID] [int] NULL,
  CONSTRAINT [PK_VenueRoom] PRIMARY KEY CLUSTERED ([VenueRoomID])
)
ON [PRIMARY]
GO