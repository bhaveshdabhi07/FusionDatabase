CREATE TABLE [dbo].[ReviewNotes] (
  [NoteID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  [Note] [varchar](255) NULL,
  [IsNote] [bit] NULL,
  [IsGoal] [bit] NULL,
  [CreatedByID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  CONSTRAINT [PK_ReviewNotes] PRIMARY KEY CLUSTERED ([NoteID])
)
ON [PRIMARY]
GO