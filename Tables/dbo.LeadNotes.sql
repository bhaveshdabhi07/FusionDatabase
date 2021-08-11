CREATE TABLE [dbo].[LeadNotes] (
  [leadNoteID] [int] IDENTITY NOT FOR REPLICATION,
  [leadid] [int] NULL,
  [Note] [varchar](1000) NULL,
  [Date] [datetime] NULL,
  [NoteTypeID] [int] NULL,
  [Subject] [varchar](1000) NULL,
  [Description] [varchar](1000) NULL,
  [Createbyid] [int] NULL,
  [ModifiedByID] [int] NULL,
  [DivID] [int] NULL,
  CONSTRAINT [PK_LeadNotes] PRIMARY KEY CLUSTERED ([leadNoteID])
)
ON [PRIMARY]
GO