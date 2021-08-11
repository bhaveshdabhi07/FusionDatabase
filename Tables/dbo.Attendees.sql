CREATE TABLE [dbo].[Attendees] (
  [AttendeeID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  [AppID] [int] NULL,
  [Accepted] [tinyint] NULL,
  [SendMessage] [tinyint] NULL,
  [Email] [varchar](150) NULL,
  CONSTRAINT [PK_Attendees] PRIMARY KEY CLUSTERED ([AttendeeID])
)
ON [PRIMARY]
GO