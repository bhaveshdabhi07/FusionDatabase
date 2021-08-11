CREATE TABLE [dbo].[JobTask] (
  [JobTaskID] [int] IDENTITY,
  [JobTask] [varchar](50) NULL,
  [JobPositionID] [int] NULL,
  [TaskType] [varchar](50) NULL,
  PRIMARY KEY CLUSTERED ([JobTaskID])
)
ON [PRIMARY]
GO