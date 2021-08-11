CREATE TABLE [dbo].[UserActivities] (
  [userActivityID] [int] IDENTITY NOT FOR REPLICATION,
  [userID] [int] NULL,
  [clientActivityID] [int] NULL
)
ON [PRIMARY]
GO