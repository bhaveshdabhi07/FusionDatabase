CREATE TABLE [dbo].[DivisionUserlevelConfig] (
  [ID] [int] IDENTITY,
  [DivisionID] [int] NOT NULL,
  [UserlevelID] [int] NOT NULL,
  CONSTRAINT [PK_DivisionUserlevelConfig] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[DivisionUserlevelConfig]
  ADD CONSTRAINT [FK_DivisionUserlevelConfig_Lookup] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[DivisionUserlevelConfig]
  ADD CONSTRAINT [FK_DivisionUserlevelConfig_UserLevel] FOREIGN KEY ([UserlevelID]) REFERENCES [dbo].[UserLevel] ([UserLevelID])
GO