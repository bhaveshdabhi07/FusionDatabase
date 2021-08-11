CREATE TABLE [dbo].[PerformanceMgmtTeam] (
  [Id] [int] IDENTITY,
  [UserID] [int] NOT NULL,
  [ProviderUserID] [int] NULL,
  [ModuleType] [int] NULL,
  [Position] [int] NULL,
  [isEnableMail] [bit] NULL,
  CONSTRAINT [PK_PerformanceMgmtTeam] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[PerformanceMgmtTeam]
  ADD CONSTRAINT [FK_PerformanceMgmtTeam_Users] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([UserID]) ON DELETE CASCADE ON UPDATE CASCADE
GO