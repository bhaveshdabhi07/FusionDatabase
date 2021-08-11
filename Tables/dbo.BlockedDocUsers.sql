CREATE TABLE [dbo].[BlockedDocUsers] (
  [DocBlockID] [int] IDENTITY,
  [DocID] [int] NULL,
  [UserLevelID] [int] NULL,
  CONSTRAINT [PK_BlockedDocUsers] PRIMARY KEY CLUSTERED ([DocBlockID])
)
ON [PRIMARY]
GO