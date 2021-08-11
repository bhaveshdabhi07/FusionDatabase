CREATE TABLE [dbo].[DeveloperTasks] (
  [DeveloperTaskID] [int] IDENTITY NOT FOR REPLICATION,
  [TaskReminderID] [int] NULL,
  [DeveloperID] [int] NULL,
  [RecurringActionID] [int] NULL
)
ON [PRIMARY]
GO