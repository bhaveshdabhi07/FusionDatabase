CREATE TABLE [dbo].[OnboardDivisionUserlevelConfig] (
  [ID] [int] IDENTITY,
  [DivisionID] [int] NOT NULL,
  [UserlevelID] [int] NOT NULL,
  CONSTRAINT [PK_OnboardDivisionUserlevelConfig] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[OnboardDivisionUserlevelConfig]
  ADD CONSTRAINT [FK_OnboardDivisionUserlevelConfig_Lookup] FOREIGN KEY ([DivisionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[OnboardDivisionUserlevelConfig]
  ADD CONSTRAINT [FK_OnboardDivisionUserlevelConfig_UserLevel] FOREIGN KEY ([UserlevelID]) REFERENCES [dbo].[UserLevel] ([UserLevelID])
GO