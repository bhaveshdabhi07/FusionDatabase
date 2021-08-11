CREATE TABLE [dbo].[CanvasNotes] (
  [canvasNoteID] [int] IDENTITY NOT FOR REPLICATION,
  [canvasid] [int] NULL,
  [NoteTypeID] [int] NULL,
  [DivID] [int] NULL,
  [Date] [datetime] NULL,
  [Subject] [varchar](50) NULL,
  [Description] [varchar](1000) NULL,
  [Note] [varchar](1000) NULL,
  [createbyid] [int] NULL,
  [ModifiedByID] [int] NULL
)
ON [PRIMARY]
GO