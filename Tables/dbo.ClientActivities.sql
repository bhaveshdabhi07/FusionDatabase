CREATE TABLE [dbo].[ClientActivities] (
  [ClientActivityID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [ProjectID] [int] NULL,
  [ClientTypeID] [int] NULL,
  [ClientStatusID] [int] NULL,
  [ProjectOwnerID] [int] NULL,
  [ActivityNotes] [varchar](1000) NULL,
  [UserID] [int] NULL,
  [ActivityID] [int] NULL,
  [ClientStatus] [tinyint] NULL,
  [aSubject] [varchar](50) NULL,
  [ActivityStatus] [varchar](50) NULL,
  [UseSLA] [int] NULL,
  [SLA] [varchar](50) NULL,
  CONSTRAINT [PK_ClientActivities] PRIMARY KEY CLUSTERED ([ClientActivityID])
)
ON [PRIMARY]
GO