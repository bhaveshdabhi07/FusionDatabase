CREATE TABLE [dbo].[AccBUDGETRevision] (
  [AccBUDGETRevisionID] [int] IDENTITY,
  [RevisionDescription] [varchar](50) NULL,
  [Revision] [int] NULL,
  PRIMARY KEY CLUSTERED ([AccBUDGETRevisionID])
)
ON [PRIMARY]
GO