CREATE TABLE [dbo].[CalendarNote] (
  [CalendarNoteID] [int] IDENTITY,
  [FromDate] [datetime] NULL,
  [ToDate] [datetime] NULL,
  [Description] [varchar](5000) NULL,
  [AddedBy] [int] NULL,
  [DateAdded] [datetime] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  CONSTRAINT [PK_CalendarNote] PRIMARY KEY CLUSTERED ([CalendarNoteID])
)
ON [PRIMARY]
GO