CREATE TABLE [dbo].[ServerInstruction] (
  [ID] [bigint] IDENTITY,
  [DateAdded] [datetime] NULL,
  [DateStarted] [datetime] NULL,
  [DateCompleted] [datetime] NULL,
  [UserID] [int] NULL,
  [TaskPending] [bit] NULL,
  [TaskStarted] [bit] NULL,
  [TaskCompleted] [bit] NULL,
  [TaskStatus] [varchar](1000) NULL,
  [Instruction] [varchar](1000) NULL,
  CONSTRAINT [PK_ServerInstruction] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO