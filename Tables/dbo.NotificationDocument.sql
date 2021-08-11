CREATE TABLE [dbo].[NotificationDocument] (
  [NotificationDocumentID] [int] IDENTITY,
  [NotificationID] [int] NULL,
  [Name] [nvarchar](500) NULL,
  [Path] [nvarchar](500) NULL
)
ON [PRIMARY]
GO