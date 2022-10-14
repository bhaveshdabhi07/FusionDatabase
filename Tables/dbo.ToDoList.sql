CREATE TABLE [dbo].[ToDoList] (
  [ToDoID] [bigint] IDENTITY,
  [UserModuleID] [int] NULL,
  [RecordID] [bigint] NULL,
  [UserID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [CompletedDate] [datetime] NULL,
  [IsComplete] [bit] NULL
)
ON [PRIMARY]
GO