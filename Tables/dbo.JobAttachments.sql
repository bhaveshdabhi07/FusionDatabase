CREATE TABLE [dbo].[JobAttachments] (
  [UploadID] [int] IDENTITY,
  [ProjectID] [int] NOT NULL,
  [Filename] [varchar](4000) NULL,
  PRIMARY KEY CLUSTERED ([UploadID])
)
ON [PRIMARY]
GO