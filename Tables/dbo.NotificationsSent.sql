CREATE TABLE [dbo].[NotificationsSent] (
  [NotificationID] [int] IDENTITY NOT FOR REPLICATION,
  [DocID] [int] NULL,
  [EntityContactID] [int] NULL,
  [EntityID] [int] NULL,
  [DocDate] [datetime] NULL,
  CONSTRAINT [PK_NotificationsSent] PRIMARY KEY CLUSTERED ([NotificationID])
)
ON [PRIMARY]
GO