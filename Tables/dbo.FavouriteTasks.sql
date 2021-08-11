CREATE TABLE [dbo].[FavouriteTasks] (
  [FavouriteTaskID] [int] IDENTITY NOT FOR REPLICATION,
  [UserID] [int] NULL,
  [TaskID] [int] NULL,
  CONSTRAINT [PK_FavouriteTasks] PRIMARY KEY CLUSTERED ([FavouriteTaskID])
)
ON [PRIMARY]
GO