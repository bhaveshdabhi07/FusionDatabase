CREATE TABLE [dbo].[UserLevel] (
  [UserLevelID] [int] IDENTITY NOT FOR REPLICATION,
  [Userlevel] [varchar](20) NULL,
  [Description] [varchar](255) NULL,
  CONSTRAINT [PK_UserLevel] PRIMARY KEY CLUSTERED ([UserLevelID])
)
ON [PRIMARY]
GO