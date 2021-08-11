CREATE TABLE [dbo].[HistoryDirectoryContact] (
  [HistoryID] [int] IDENTITY,
  [DirectoryHistory] [int] NOT NULL,
  [DirectoryID] [int] NULL,
  [entitycontactid] [int] NULL,
  CONSTRAINT [PK_HistoryDirectoryContact] PRIMARY KEY CLUSTERED ([HistoryID])
)
ON [PRIMARY]
GO