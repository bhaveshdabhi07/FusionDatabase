CREATE TABLE [dbo].[UserEcEmailFolder] (
  [UserID] [int] NOT NULL,
  [EntityContactID] [int] NOT NULL,
  [SentFolder] [varchar](500) NULL,
  [RecievedFolder] [varchar](500) NULL,
  CONSTRAINT [PK_UserEcEmailFolder] PRIMARY KEY CLUSTERED ([UserID], [EntityContactID])
)
ON [PRIMARY]
GO