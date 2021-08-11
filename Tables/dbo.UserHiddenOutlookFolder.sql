CREATE TABLE [dbo].[UserHiddenOutlookFolder] (
  [UserID] [int] NOT NULL,
  [FolderID] [varchar](850) NOT NULL,
  CONSTRAINT [PK_UserHiddenOutlookFolder] PRIMARY KEY CLUSTERED ([UserID], [FolderID])
)
ON [PRIMARY]
GO