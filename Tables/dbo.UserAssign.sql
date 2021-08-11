CREATE TABLE [dbo].[UserAssign] (
  [userassignID] [int] IDENTITY NOT FOR REPLICATION,
  [userid] [int] NULL,
  [staffid] [int] NULL,
  CONSTRAINT [PK_UserAssign] PRIMARY KEY CLUSTERED ([userassignID])
)
ON [PRIMARY]
GO