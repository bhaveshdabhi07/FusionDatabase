CREATE TABLE [dbo].[NoteDocument] (
  [NoteDocumentID] [int] IDENTITY,
  [NoteID] [int] NOT NULL,
  [DocumentTypeID] [int] NULL,
  [FilePath] [nvarchar](max) NULL,
  CONSTRAINT [PK_NoteDocument] PRIMARY KEY CLUSTERED ([NoteDocumentID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO