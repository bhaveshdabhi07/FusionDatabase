CREATE TABLE [dbo].[EmailContact] (
  [LineID] [int] IDENTITY,
  [UserID] [int] NULL,
  [EmailAddress] [varchar](500) NULL,
  [DateAdded] [datetime] NULL,
  CONSTRAINT [PK_EmailIDs] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO