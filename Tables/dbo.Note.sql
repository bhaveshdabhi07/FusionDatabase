CREATE TABLE [dbo].[Note] (
  [NoteID] [int] IDENTITY,
  [NarrationID] [int] NULL,
  [Line] [int] NULL,
  [Notation] [varchar](500) NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([NoteID])
)
ON [PRIMARY]
GO