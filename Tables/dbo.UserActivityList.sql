CREATE TABLE [dbo].[UserActivityList] (
  [userActivityListID] [int] IDENTITY NOT FOR REPLICATION,
  [userID] [int] NULL,
  [clientActivityListID] [int] NULL,
  [clientActivityID] [int] NULL
)
ON [PRIMARY]
GO