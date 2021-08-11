CREATE TABLE [dbo].[AccommodationHistory] (
  [AccommodationHistoryID] [int] IDENTITY,
  [RoomID] [int] NULL,
  [EntityID] [int] NULL,
  [EntitycontactID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [StatusID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [ModifiedBy] [int] NULL,
  [Comments] [varchar](500) NULL,
  [AccommodationID] [int] NULL,
  [ISSMS] [bit] NULL,
  [ISEmail] [bit] NULL,
  [Statuses] [varchar](50) NULL
)
ON [PRIMARY]
GO