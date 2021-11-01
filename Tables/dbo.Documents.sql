CREATE TABLE [dbo].[Documents] (
  [DocumentID] [int] IDENTITY,
  [DocumentName] [varchar](500) NULL,
  [FileName] [varchar](500) NULL,
  [Description] [varchar](8000) NULL,
  [StaffID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [DocumentType] [int] NULL,
  [UserProfileID] [int] NULL,
  [IsPolicyDocument] [bit] NULL,
  [IsDownloaded] [bit] NULL,
  [IsMiDoc] [bit] NULL,
  PRIMARY KEY CLUSTERED ([DocumentID])
)
ON [PRIMARY]
GO