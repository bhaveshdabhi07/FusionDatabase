CREATE TABLE [dbo].[TicketSignOff] (
  [SignoffID] [int] IDENTITY,
  [TicketID] [int] NULL,
  [TimesheetID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [Signature] [image] NULL,
  CONSTRAINT [PK_TicketSignOff] PRIMARY KEY CLUSTERED ([SignoffID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO