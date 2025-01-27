CREATE TABLE [dbo].[ToDoList] (
  [ToDoID] [bigint] IDENTITY,
  [UserModuleID] [int] NULL,
  [RecordID] [bigint] NULL,
  [UserID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [CompletedDate] [datetime] NULL,
  [IsComplete] [bit] NULL,
  [SubModuleID] [int] NULL,
  [Priority] [int] NULL,
  [RemovedDate] [datetime] NULL,
  [IsRemoved] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_ToDoList] PRIMARY KEY CLUSTERED ([ToDoID])
)
ON [PRIMARY]
GO