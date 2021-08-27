CREATE TABLE [dbo].[ProjContacts] (
  [JobContID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityContactID] [int] NULL,
  [ProjectID] [int] NULL,
  [IsHold] [int] NULL,
  CONSTRAINT [PK_ProjContacts] PRIMARY KEY CLUSTERED ([JobContID])
)
ON [PRIMARY]
GO

CREATE INDEX [PK_EntityContactID_ProjContact]
  ON [dbo].[ProjContacts] ([EntityContactID])
  ON [PRIMARY]
GO

CREATE INDEX [PK_ProjectID_ProjContact]
  ON [dbo].[ProjContacts] ([ProjectID])
  ON [PRIMARY]
GO