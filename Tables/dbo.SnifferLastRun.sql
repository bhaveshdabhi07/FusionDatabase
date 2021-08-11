CREATE TABLE [dbo].[SnifferLastRun] (
  [lastID] [int] IDENTITY,
  [LastRunID] [int] NULL,
  [emailID] [int] NULL,
  CONSTRAINT [PK_SnifferLastRun] PRIMARY KEY CLUSTERED ([lastID])
)
ON [PRIMARY]
GO