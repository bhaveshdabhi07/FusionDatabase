CREATE TABLE [dbo].[NoticeDivision] (
  [NoticeDivisionID] [int] IDENTITY,
  [NoteID] [int] NOT NULL,
  [DivisionID] [int] NOT NULL,
  CONSTRAINT [PK_NoticeDivision] PRIMARY KEY CLUSTERED ([NoticeDivisionID])
)
ON [PRIMARY]
GO