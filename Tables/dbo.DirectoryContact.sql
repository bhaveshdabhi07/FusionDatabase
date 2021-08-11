CREATE TABLE [dbo].[DirectoryContact] (
  [DirectoryContacID] [int] IDENTITY,
  [DirectoryID] [int] NULL,
  [entitycontactid] [int] NULL,
  CONSTRAINT [PK_DirectoryContact] PRIMARY KEY CLUSTERED ([DirectoryContacID])
)
ON [PRIMARY]
GO