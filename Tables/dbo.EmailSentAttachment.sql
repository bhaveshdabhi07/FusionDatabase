CREATE TABLE [dbo].[EmailSentAttachment] (
  [EmailSentAttachmentID] [int] IDENTITY,
  [EmailSentLogID] [bigint] NULL,
  [AttachmentPath] [nvarchar](max) NULL,
  [FileName] [varchar](500) NULL,
  CONSTRAINT [PK_EmailSentAttachment] PRIMARY KEY CLUSTERED ([EmailSentAttachmentID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO