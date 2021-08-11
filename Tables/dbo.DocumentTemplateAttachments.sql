CREATE TABLE [dbo].[DocumentTemplateAttachments] (
  [AttachmentID] [int] IDENTITY,
  [TemplateID] [int] NULL,
  [Path] [varchar](1000) NULL,
  [FileName] [varchar](500) NULL,
  CONSTRAINT [PK_DocumentTemplateAttachments] PRIMARY KEY CLUSTERED ([AttachmentID])
)
ON [PRIMARY]
GO