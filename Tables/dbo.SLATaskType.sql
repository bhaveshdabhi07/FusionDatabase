CREATE TABLE [dbo].[SLATaskType] (
  [SLATaskTypeID] [int] IDENTITY,
  [SLAID] [int] NULL,
  [TaskTypeID] [int] NULL,
  CONSTRAINT [PK_SLATaskType] PRIMARY KEY CLUSTERED ([SLATaskTypeID])
)
ON [PRIMARY]
GO