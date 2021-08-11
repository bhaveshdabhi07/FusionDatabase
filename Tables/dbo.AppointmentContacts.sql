CREATE TABLE [dbo].[AppointmentContacts] (
  [ApptContID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [apptID] [int] NULL,
  CONSTRAINT [PK_AppointmentContacts] PRIMARY KEY CLUSTERED ([ApptContID])
)
ON [PRIMARY]
GO