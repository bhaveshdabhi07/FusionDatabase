CREATE TABLE [dbo].[DirectoryHoldingContact] (
  [DirectoryContacID] [int] IDENTITY,
  [DirectoryID] [int] NULL,
  [entitycontactid] [int] NULL,
  CONSTRAINT [PK_DirectoryHoldingContact] PRIMARY KEY CLUSTERED ([DirectoryContacID])
)
ON [PRIMARY]
GO