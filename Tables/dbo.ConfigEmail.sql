CREATE TABLE [dbo].[ConfigEmail] (
  [Id] [int] IDENTITY,
  [Email] [nvarchar](4000) NULL,
  [Text] [nvarchar](4000) NULL,
  [DocumentName] [varchar](1000) NULL,
  [URL] [nvarchar](max) NULL,
  [ModuleID] [int] NULL,
  [HelpFileDescription] [nvarchar](max) NULL,
  PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO