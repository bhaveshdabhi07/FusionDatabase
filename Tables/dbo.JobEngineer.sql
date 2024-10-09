CREATE TABLE [dbo].[JobEngineer] (
  [JobEngineerID] [int] IDENTITY,
  [ProjectID] [int] NOT NULL,
  [UserID] [int] NOT NULL,
  CONSTRAINT [PK_JobEngineer] PRIMARY KEY CLUSTERED ([JobEngineerID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[JobEngineer]
  ADD CONSTRAINT [FK_JobEngineer_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[JobEngineer]
  ADD CONSTRAINT [FK_JobEngineer_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID])
GO