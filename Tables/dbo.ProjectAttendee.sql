CREATE TABLE [dbo].[ProjectAttendee] (
  [AttendeeID] [int] IDENTITY NOT FOR REPLICATION,
  [ProjectID] [int] NULL,
  [EntityContactID] [int] NULL,
  [EntityID] [int] NULL,
  [CostExVat] [money] NULL,
  [isConfirmed] [bit] NULL,
  [hasAttended] [bit] NULL,
  [DateConfirmed] [datetime] NULL,
  [NoOfAttendees] [int] NULL,
  CONSTRAINT [PK_Attendee] PRIMARY KEY CLUSTERED ([AttendeeID])
)
ON [PRIMARY]
GO