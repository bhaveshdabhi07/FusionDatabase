CREATE TABLE [dbo].[CommonDocument] (
  [CommonDocId] [int] IDENTITY,
  [CommonId] [int] NULL,
  [CommonType] [nvarchar](max) NULL,
  [LabelName] [nvarchar](max) NULL,
  [FileName] [nvarchar](max) NULL,
  [Description] [nvarchar](max) NULL,
  [DocumentTypeId] [int] NULL,
  [DateAdded] [datetime] NULL,
  [AddedBy] [int] NULL,
  [IsSigned] [bit] NULL,
  [DocumentTemplateID] [int] NULL,
  [IsApproved] [bit] NULL,
  [ExpiryDate] [datetime] NULL,
  CONSTRAINT [PK_CommonDocument] PRIMARY KEY CLUSTERED ([CommonDocId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO