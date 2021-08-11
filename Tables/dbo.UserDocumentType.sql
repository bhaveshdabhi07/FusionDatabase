CREATE TABLE [dbo].[UserDocumentType] (
  [UserDocumenTypeID] [int] IDENTITY,
  [UserID] [int] NULL,
  [DocumentTypeID] [int] NULL,
  CONSTRAINT [PK_UserDocumentType] PRIMARY KEY CLUSTERED ([UserDocumenTypeID])
)
ON [PRIMARY]
GO